import { useEffect, useRef, useState } from 'react';
import { toast } from 'sonner';
import { useApp } from '../context/AppContext';

export function ReportDialog({profileId, kind, editId, onClose}: {profileId:string;kind:'reports'|'delete-requests';editId?:string;onClose:()=>void}) {
  const {options,isLoggedIn} = useApp();
  const [reasons,setReasons] = useState<{id:string;label:string}[]>([]);
  const [reason,setReason] = useState(''), [detail,setDetail] = useState(''), [error,setError] = useState('');
  const [loading,setLoading] = useState(true), [saving,setSaving] = useState(false);
  const busy = useRef(false);
  const deletion = kind === 'delete-requests', title = deletion ? '削除を申請する' : editId ? '編集履歴を通報する' : '通報する';
  const endpoint = `/api/profiles/${encodeURIComponent(profileId)}/${kind}`;
  useEffect(()=>{
    let active=true;
    fetch(endpoint).then(async response=>{
      const data=await response.json(); if(!response.ok) throw new Error(data.message);
      if(active) setReasons(data.reasons);
    }).catch(()=>{if(active) setError('理由を読み込めませんでした。閉じてもう一度お試しください。');})
      .finally(()=>{if(active) setLoading(false);});
    return ()=>{active=false;};
  },[endpoint]);
  async function submit(event: React.FormEvent) {
    event.preventDefault(); if(busy.current || !reason || !detail.trim()) return;
    busy.current=true; setSaving(true); setError('');
    try {
      const response=await fetch(endpoint,{method:'POST',headers:{'Content-Type':'application/json','X-Vtuber-Request':'1'},body:JSON.stringify({reasonId:reason,detail,editId})});
      const data=await response.json(); if(!response.ok) throw new Error(data.message || '保存できませんでした。');
      toast.success(deletion ? '削除申請を保存しました。判断が完了するまで公開は継続されます。' : '通報を保存しました。');
      onClose();
    } catch(error) {setError(error instanceof Error ? error.message : '通信に失敗しました。');}
    finally {busy.current=false;setSaving(false);}
  }
  return <div className="fixed inset-0 z-50 bg-black/70 flex items-center justify-center p-4" onClick={()=>{if(!busy.current) onClose();}}>
    <form role="dialog" aria-modal="true" aria-label={title} onSubmit={submit} onClick={event=>event.stopPropagation()} className="bg-white rounded-lg p-6 w-full max-w-lg space-y-4">
      <h2 className="text-lg font-semibold">{title}</h2>
      {deletion && <p className="text-sm text-gray-600">管理者の承認後に削除されます。申請した時点では公開は継続されます。</p>}
      <label className="block">{deletion ? '削除申請理由' : '通報理由'}（必須）
        <select required disabled={loading || saving} value={reason} onChange={event=>setReason(event.target.value)} className="block w-full border rounded p-2 mt-1">
          <option value="">{loading ? '読み込み中...' : '選択してください'}</option>
          {reasons.map(item=><option key={item.id} value={item.id}>{item.label}</option>)}
        </select>
      </label>
      <label className="block">詳細（必須）<textarea required rows={4} disabled={saving} value={detail} onChange={event=>setDetail(event.target.value)} className="block w-full border rounded p-2 mt-1" /></label>
      {error && <p role="alert" className="text-red-600">{error}</p>}
      {(!options.canWrite || !isLoggedIn) && <p>この環境では送信できません。ログイン状態を確認してください。</p>}
      <div className="flex justify-end gap-3">
        <button type="button" disabled={saving} onClick={onClose} className="border rounded px-4 py-2">キャンセル</button>
        <button disabled={saving || loading || !reason || !detail.trim() || !options.canWrite || !isLoggedIn} className="bg-red-600 text-white rounded px-4 py-2 disabled:opacity-40">{saving ? '送信中...' : title}</button>
      </div>
    </form>
  </div>;
}
