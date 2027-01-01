import { createContext, useContext, useEffect, useState, useRef, ReactNode } from 'react';
import { VTuberProfile } from '../types';
import { toast } from 'sonner';

const themes = ['default','darkmode','heisei_profile','heisei_zenryaku'];
type ProfileInput = Omit<VTuberProfile, 'id' | 'createdAt'>;
type Options = { canWrite: boolean; imageLimit: number; activityStatuses: {value:string;label:string}[]; snsOptions:{value:string;label:string}[] };
interface AppContextType {
  profiles: VTuberProfile[];
  loading: boolean;
  error: string;
  options: Options;
  isLoggedIn: boolean;
  loginService: string;
  applyTheme: (theme: string) => void;
  likedProfileIds: string[];
  handleLogin: (service: string) => void;
  handleLogout: () => void;
  handleAddProfile: (profile: ProfileInput) => Promise<VTuberProfile>;
  handleEditProfile: (id: string, profile: ProfileInput) => Promise<VTuberProfile>;
  handleDeleteProfile: (id: string) => void;
  handleToggleLike: (profileId: string) => void;
}
const AppContext = createContext<AppContextType | null>(null);
export const hydrateProfile = (p: any): VTuberProfile => ({ ...p, createdAt: new Date(p.createdAt), updatedAt: p.updatedAt ? new Date(p.updatedAt) : undefined });
export async function apiRequest(url: string, method = 'GET', body?: unknown) {
  const response = await fetch(url, { method, headers: {'Content-Type':'application/json', 'X-Vtuber-Request':'1'}, ...(body === undefined ? {} : {body:JSON.stringify(body)}) });
  const data = await response.json().catch(() => null);
  if (!response.ok) throw new Error(data?.message || '通信に失敗しました。');
  return data;
}
export function AppProvider({ children }: { children: ReactNode }) {
  const [profiles, setProfiles] = useState<VTuberProfile[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [options, setOptions] = useState<Options>({canWrite:false,imageLimit:10,activityStatuses:[],snsOptions:[]});
  const [isLoggedIn, setIsLoggedIn] = useState(false);
  const [theme,setTheme] = useState('default');
  const applyTheme = (value: string) => setTheme(themes.includes(value) ? value : 'default');
  useEffect(()=>{
    document.documentElement.dataset.theme=isLoggedIn ? theme : 'default';
    document.documentElement.classList.toggle('dark',isLoggedIn && theme==='darkmode');
  },[theme,isLoggedIn]);
  useEffect(()=>{
    if(!isLoggedIn) {setTheme('default');return;}
    let active=true;
    apiRequest('/api/my-theme').then(result=>{
      if(active) applyTheme(result.options.find((t:{id:string;value:string})=>t.id===result.themeId)?.value || 'default');
    }).catch(()=>{if(active) toast.error('テーマを読み込めませんでした。マイページで再読み込みしてください。');});
    return ()=>{active=false;};
  },[isLoggedIn]);
  const [likedProfileIds, setLikedProfileIds] = useState<string[]>([]);
  const likeRequests = useRef(new Set<string>());
  useEffect(() => {
    let active = true;
    Promise.all([apiRequest('/api/profiles'), apiRequest('/api/profile-options')]).then(([rows, settings]) => {
      if (!active) return;
      setProfiles(rows.map(hydrateProfile)); setOptions(settings); setIsLoggedIn(settings.canWrite); setLikedProfileIds(settings.likedProfileIds || []);
    }).catch(e => { if (active) setError(e.message); }).finally(() => { if (active) setLoading(false); });
    return () => { active = false; };
  }, []);
  const save = async (profile: ProfileInput, id?: string) => {
    if (!isLoggedIn || !options.canWrite) throw new Error('開発用ユーザーでログインしてください。');
    const updated = hydrateProfile(await apiRequest(id ? `/api/profiles/${encodeURIComponent(id)}` : '/api/profiles', id ? 'PUT' : 'POST', profile));
    setProfiles(prev => id ? prev.map(p => p.id === id ? updated : p) : [updated,...prev]);
    if (id && id !== updated.id) setLikedProfileIds(prev=>prev.map(i=>i===id ? updated.id : i));
    return updated;
  };
  const handleToggleLike = async (id: string) => {
    if (!isLoggedIn || !options.canWrite) { toast.info('開発用ユーザーでログインしてください。'); return; }
    if (likeRequests.current.has(id)) return;
    likeRequests.current.add(id);
    try {
      const result = await apiRequest(`/api/profiles/${encodeURIComponent(id)}/likes`,'PUT',{liked:!likedProfileIds.includes(id)});
      setLikedProfileIds(prev=>result.liked ? [...new Set([...prev,id])] : prev.filter(i=>i!==id));
      setProfiles(prev=>prev.map(p=>p.id===id ? {...p,likeCount:result.count} : p));
    } catch(error) { toast.error(error instanceof Error ? error.message : 'いいねを保存できませんでした。'); }
    finally { likeRequests.current.delete(id); }
  };
  return <AppContext.Provider value={{
    profiles, loading, error, options, isLoggedIn, applyTheme, loginService:isLoggedIn ? 'ローカル開発用ユーザー' : '',
    likedProfileIds:isLoggedIn ? likedProfileIds : [],
    handleLogin:() => { if (options.canWrite) {setIsLoggedIn(true);toast.info('ローカル開発用ユーザーで操作します。');} else toast.info('ログイン機能は準備中です。'); },
    handleLogout:() => setIsLoggedIn(false),
    handleAddProfile:profile => save(profile), handleEditProfile:(id,profile) => save(profile,id),
    handleDeleteProfile:() => toast.info('編集画面の「削除を申請する」から申請してください。'),
    handleToggleLike,
  }}>{children}</AppContext.Provider>;
}
export function useApp() {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error('useApp must be used within AppProvider');
  return ctx;
}
