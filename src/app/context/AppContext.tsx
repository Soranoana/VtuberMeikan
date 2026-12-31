import { createContext, useContext, useEffect, useState, useRef, ReactNode } from 'react';
import { VTuberProfile } from '../types';
import { toast } from 'sonner';

type ProfileInput = Omit<VTuberProfile, 'id' | 'createdAt'>;
type Options = { canWrite: boolean; imageLimit: number; activityStatuses: {value:string;label:string}[]; snsOptions:{value:string;label:string}[] };
interface AppContextType {
  profiles: VTuberProfile[];
  loading: boolean;
  error: string;
  options: Options;
  isLoggedIn: boolean;
  loginService: string;
  likedProfileIds: string[];
  recentlyEditedProfileIds: string[];
  editsLikedByVTuberIds: string[];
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
  const [likedProfileIds, setLikedProfileIds] = useState<string[]>([]);
  const likeRequests = useRef(new Set<string>());
  const [recentlyEditedProfileIds, setRecentlyEditedProfileIds] = useState<string[]>([]);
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
    setRecentlyEditedProfileIds(prev => [updated.id,...prev.filter(i => i !== id && i !== updated.id).slice(0,9)]);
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
    profiles, loading, error, options, isLoggedIn, loginService:isLoggedIn ? 'ローカル開発用ユーザー' : '',
    likedProfileIds:isLoggedIn ? likedProfileIds : [], recentlyEditedProfileIds, editsLikedByVTuberIds:[],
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
