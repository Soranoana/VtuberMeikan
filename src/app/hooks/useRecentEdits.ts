import { useCallback, useEffect, useRef, useState } from 'react';
import { apiRequest } from '../context/AppContext';

export function useRecentEdits(enabled = true) {
  const [recentIds,setRecentIds] = useState<string[]|null>(null);
  const [recentError,setRecentError] = useState('');
  const request = useRef(false);
  const loadRecentEdits = useCallback(async () => {
    if(!enabled || request.current) return;
    request.current=true;setRecentError('');
    try {setRecentIds((await apiRequest('/api/my-recent-edits')).profileIds);}
    catch(error) {setRecentError(error instanceof Error ? error.message : '編集履歴を読み込めませんでした。');}
    finally {request.current=false;}
  },[enabled]);
  useEffect(()=>{void loadRecentEdits();},[loadRecentEdits]);
  return {recentIds:enabled ? recentIds : null,recentError:enabled ? recentError : '',loadRecentEdits};
}
