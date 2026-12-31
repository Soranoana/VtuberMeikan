import { useRouter } from 'next/router';
import { ProfileFormPage } from '../components/ProfileFormPage';
import { useApp } from '../context/AppContext';
import { toast } from 'sonner';

export function NewProfilePage() {
  const router = useRouter();
  const { handleAddProfile } = useApp();

  return (
    <ProfileFormPage
      onSubmit={async (profile) => {
        const newProfile = await handleAddProfile(profile);
        toast.success('登録完了しました！', { description: 'VTuberが正常に登録されました' });
        router.push(`/vtuber/${encodeURIComponent(newProfile.id)}`);
      }}
      onCancel={() => router.back()}
    />
  );
}
