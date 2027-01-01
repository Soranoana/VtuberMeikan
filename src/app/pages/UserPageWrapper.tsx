import { useRouter } from 'next/router';
import { useEffect } from 'react';
import { UserPage } from '../components/UserPage';
import { useApp } from '../context/AppContext';

export function UserPageWrapper() {
  const router = useRouter();
  const { profiles, isLoggedIn, loginService, recentlyEditedProfileIds, handleLogout } = useApp();

  useEffect(() => {
    if (!isLoggedIn) router.replace('/login');
  }, [isLoggedIn, router]);

  if (!isLoggedIn) return null;

  const recentlyEditedProfiles = profiles.filter(p => recentlyEditedProfileIds.includes(p.id));

  return (
    <UserPage
      loginService={loginService}
      profiles={profiles}
      recentlyEditedProfiles={recentlyEditedProfiles}
      onSelectProfile={(p) => router.push(`/vtuber/${p.id}`)}
      onLogout={() => { handleLogout(); router.push('/'); }}
    />
  );
}
