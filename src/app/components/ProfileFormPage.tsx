import { useState } from 'react';
import { useApp } from '../context/AppContext';
import { toast } from 'sonner';
import { Button } from './ui/button';
import { Input } from './ui/input';
import { Textarea } from './ui/textarea';
import { Label } from './ui/label';
import { Card } from './ui/card';
import { Badge } from './ui/badge';
import { VTuberProfile } from '../App';
import { AdBanner } from './AdBanner';
import { adConfig } from '../config/adConfig';
import {
  Save,
  X,
  Upload,
  Image as ImageIcon,
  Eye,
  EyeOff,
  Globe,
  CheckCircle,
  Calendar,
  Cake,
  Building2,
  Heart,
  User,
  Droplet,
  Ruler,
  ThumbsUp,
  ThumbsDown,
  Sparkles,
  Target,
  MessageCircle,
  History,
  ArrowLeft,
  Plus,
  Video,
  Link
} from 'lucide-react';
import ReactMarkdown from 'react-markdown';
import { SnsLinksEditor, SnsIconDisplay, newSnsLink, type SnsLink } from './SnsLinksEditor';

interface ProfileFormPageProps {
  onSubmit: (profile: Omit<VTuberProfile, 'id' | 'createdAt'>) => void | Promise<void>;
  onCancel: () => void;
  initialData?: VTuberProfile;
}

export function ProfileFormPage({ onSubmit, onCancel, initialData }: ProfileFormPageProps) {
  const { options, isLoggedIn } = useApp();
  const [saving, setSaving] = useState(false);
  const [readingImages, setReadingImages] = useState(false);
  const [saveError, setSaveError] = useState('');
  const [images, setImages] = useState<NonNullable<VTuberProfile['images']>>(initialData?.images || []);
  const imagePreview = images[0]?.dataUrl || images[0]?.url || '';
  const [isConfirmMode, setIsConfirmMode] = useState(false);
  const [formData, setFormData] = useState({
    name: initialData?.name || '',
    profileUrlId: initialData?.id || '',
    birthdayType: initialData?.birthdayType || '',
    birthdayDate: initialData?.birthdayDate || '',
    birthdayText: initialData?.birthdayText || '',
    activityStatusKey: initialData?.activityStatusKey || 'ready',
    nickname: initialData?.nickname || '',
    affiliation: initialData?.affiliation || '',
    birthday: initialData?.birthday || '',
    debut: initialData?.debut || '',
    bloodType: initialData?.bloodType || '',
    height: initialData?.height || '',
    favoriteThings: initialData?.favoriteThings || '',
    dislikedThings: initialData?.dislikedThings || '',
    hobby: initialData?.hobby || '',
    catchphrase: initialData?.catchphrase || '',
    dream: initialData?.dream || '',
    message: initialData?.message || '',
    oneWord: initialData?.oneWord || '',
    activityHistory: initialData?.activityHistory || '',
    activityGenre: initialData?.activityGenre || '',
    imageUrl: initialData?.imageUrl || '',
    tags: initialData?.tags?.join(', ') || '',
    youtubeUrl: initialData?.youtubeUrl || '',
    xUrl: initialData?.xUrl || '',
    tiktokUrl: initialData?.tiktokUrl || '',
    websiteUrl: initialData?.websiteUrl || '',
    freeDescription: initialData?.freeDescription || '',
  });

  const [showMarkdownPreview, setShowMarkdownPreview] = useState(false);
  const [videoUrls, setVideoUrls] = useState<string[]>(initialData?.videoUrls || ['']);

  // SNSリンク: 既存データから初期化
  const [snsLinks, setSnsLinks] = useState<SnsLink[]>(() => {
    if (initialData?.snsLinks?.length) {
      return initialData.snsLinks.map((l, i) => ({ ...l, id: `sns-init-${i}` }));
    }
    const initial: SnsLink[] = [];
    let c = 0;
    if (initialData?.youtubeUrl) initial.push({ id: `sns-init-${c++}`, icon: 'youtube', label: 'YouTube', url: initialData.youtubeUrl });
    if (initialData?.xUrl)       initial.push({ id: `sns-init-${c++}`, icon: 'x',       label: 'X（旧Twitter）', url: initialData.xUrl });
    if (initialData?.tiktokUrl)  initial.push({ id: `sns-init-${c++}`, icon: 'tiktok',  label: 'TikTok', url: initialData.tiktokUrl });
    if (initialData?.websiteUrl) initial.push({ id: `sns-init-${c++}`, icon: 'globe',   label: 'Webサイト', url: initialData.websiteUrl });
    return initial;
  });

  // 動画URLの追加
  const handleAddVideoUrl = () => {
    if (videoUrls.length < 12) {
      setVideoUrls([...videoUrls, '']);
    }
  };

  // 動画URLの削除
  const handleRemoveVideoUrl = (index: number) => {
    if (videoUrls.length > 1) {
      setVideoUrls(videoUrls.filter((_, i) => i !== index));
    } else {
      setVideoUrls(['']);
    }
  };

  // 動画URLの変更
  const handleVideoUrlChange = (index: number, value: string) => {
    const newVideoUrls = [...videoUrls];
    newVideoUrls[index] = value;
    setVideoUrls(newVideoUrls);
  };

  const handleConfirm = (e: React.FormEvent) => {
    e.preventDefault();
    setIsConfirmMode(true);
  };

  const handleSave = async () => {
    if (saving) return;
    setSaving(true); setSaveError('');
    try {
    const tagsArray = formData.tags
      .split(',')
      .map(tag => tag.trim())
      .filter(tag => tag !== '');
    
    const filteredVideoUrls = videoUrls.filter(url => url.trim() !== '');
    const filteredSnsLinks = snsLinks.filter(l => l.url.trim() !== '').map(({ id: _id, ...rest }) => rest);

    await onSubmit({
      revision: initialData?.revision,
      images: images.map((image, index) => ({...image, displayOrder:index + 1})),
      ...formData,
      tags: tagsArray,
      imageUrl: imagePreview,
      videoUrls: filteredVideoUrls,
      snsLinks: filteredSnsLinks,
      // 旧フィールドはsnsLinksで管理するためクリア
      youtubeUrl: undefined,
      xUrl: undefined,
      tiktokUrl: undefined,
      websiteUrl: undefined,
    });
    } catch (error) { setSaveError(error instanceof Error ? error.message : '保存できませんでした。'); }
    finally { setSaving(false); }
  };

  const handleChange = (field: string, value: string) => {
    setFormData(prev => ({ ...prev, [field]: value }));
  };

  const handleImageUpload = async (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files || []); e.target.value = '';
    if (images.length + files.length > options.imageLimit) { toast.error(`画像は${options.imageLimit}枚までです。`); return; }
    if (files.some(f => !['image/png','image/jpeg','image/webp'].includes(f.type) || f.size > 5 * 1024 * 1024)) { toast.error('PNG・JPEG・WebP、1枚5MB以下で選択してください。'); return; }
    setReadingImages(true);
    try {
      const added = await Promise.all(files.map(file => new Promise<string>((resolve,reject) => {
        const reader = new FileReader(); reader.onload = () => resolve(String(reader.result)); reader.onerror = () => reject(new Error('画像を読み込めません。')); reader.readAsDataURL(file);
      })));
      setImages(prev => [...prev,...added.map(dataUrl => ({dataUrl,displayOrder:0}))]);
    } catch { toast.error('画像を読み込めません。'); } finally { setReadingImages(false); }
  };
  const moveImage = (index:number, delta:number) => setImages(prev => {
    const next = [...prev]; [next[index],next[index+delta]] = [next[index+delta],next[index]]; return next;
  });
  const birthdayDisplay = formData.birthdayType === 'date' ? formData.birthdayDate.replace(/^(\d{4})-(\d{2})-(\d{2})$/, (_,y,m,d)=>`${y}年${Number(m)}月${Number(d)}日`) : formData.birthdayType === 'free_text' ? formData.birthdayText : '';

  // 確認画面用のプロフィールデータ
  const previewProfile: Omit<VTuberProfile, 'id' | 'createdAt'> = {
    ...formData,
    birthday: birthdayDisplay,
    tags: formData.tags.split(',').map(tag => tag.trim()).filter(tag => tag !== ''),
    imageUrl: imagePreview,
    videoUrls: videoUrls.filter(url => url.trim() !== ''),
    snsLinks: snsLinks.filter(l => l.url.trim() !== '').map(({ id: _id, ...rest }) => rest),
  };

  if (!options.canWrite || !isLoggedIn) return <p>保存にはローカル開発用ユーザーでのログインが必要です。</p>;

  // 確認画面の表示
  if (isConfirmMode) {
    return (
      <div className="min-h-[calc(100vh-80px)] bg-gradient-to-b from-blue-50 to-white p-4 md:p-6">
        <div className="max-w-5xl mx-auto space-y-6">
          {/* 上部広告 */}
          {adConfig.newProfileTop && (
            <AdBanner position="new-profile-top" variant="horizontal" />
          )}

          {/* 確認画面であることを示すヘッダー */}
          <div className="bg-gradient-to-r from-yellow-100 to-orange-100 border-4 border-yellow-400 rounded-lg p-6 shadow-lg">
            <div className="flex items-center gap-3 mb-2">
              <CheckCircle className="w-8 h-8 text-yellow-700" />
              <h2 className="text-2xl text-yellow-900">入力内容の確認</h2>
            </div>
            <p className="text-sm text-yellow-800">
              以下の内容で登録します。内容を確認して「保存する」ボタンを押してください。
            </p>
          </div>

          {/* プレビューカード */}
          <Card className="bg-white border-4 border-yellow-400 shadow-2xl overflow-hidden mb-6">
            <div className="p-8">
              <div className="flex flex-col lg:flex-row gap-8">
                {/* 左カラム：画像 */}
                <div className="lg:w-1/3">
                  {previewProfile.imageUrl && (
                    <div className="aspect-square rounded-lg overflow-hidden shadow-lg">
                      <img
                        src={previewProfile.imageUrl}
                        alt={previewProfile.name}
                        className="w-full h-full object-cover"
                      />
                    </div>
                  )}
                </div>

                {/* 右カラム：詳細情報 */}
                <div className="lg:w-2/3 space-y-6">
                  {/* 名前とニックネーム */}
                  <div>
                    <div className="flex items-center gap-3 mb-2">
                      <h1 className="text-blue-900">{previewProfile.name || '（未入力）'}</h1>
                      {previewProfile.nickname && (
                        <span className="text-xl text-gray-500">({previewProfile.nickname})</span>
                      )}
                    </div>
                    {previewProfile.catchphrase && (
                      <p className="text-blue-700 italic">「{previewProfile.catchphrase}」</p>
                    )}
                  </div>

                  {/* タグ */}
                  {previewProfile.tags && previewProfile.tags.length > 0 && (
                    <div className="flex flex-wrap gap-2">
                      {previewProfile.tags.map((tag, idx) => (
                        <Badge
                          key={idx}
                          className="bg-blue-100 text-blue-700 border-blue-300 px-3 py-1"
                        >
                          #{tag}
                        </Badge>
                      ))}
                    </div>
                  )}

                  {/* ひとこと */}
                  {previewProfile.oneWord && (
                    <Card className="bg-blue-50 border-blue-200 p-4">
                      <p className="text-blue-900">{previewProfile.oneWord}</p>
                    </Card>
                  )}

                  {/* SNSリンク */}
                  {previewProfile.snsLinks && previewProfile.snsLinks.length > 0 && (
                    <div>
                      <h3 className="text-blue-900 mb-3 flex items-center gap-2">
                        <Link className="w-5 h-5" />
                        SNS・リンク
                      </h3>
                      <div className="flex flex-wrap gap-3">
                        {previewProfile.snsLinks.map((link, idx) => (
                          <div key={idx} className="flex items-center gap-2 px-4 py-2 bg-blue-50 border-2 border-blue-200 rounded-lg">
                            {link.icon !== 'none' && <SnsIconDisplay icon={link.icon} className="w-5 h-5" />}
                            <span className="text-blue-700">{link.label || link.url}</span>
                          </div>
                        ))}
                      </div>
                    </div>
                  )}

                  {/* 基本情報 */}
                  <div>
                    <h3 className="text-blue-900 mb-3 flex items-center gap-2">
                      <User className="w-5 h-5" />
                      基本情報
                    </h3>
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
                      {previewProfile.affiliation && (
                        <div className="flex items-start gap-3">
                          <Building2 className="w-5 h-5 text-blue-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">所属</p>
                            <p className="text-gray-800">{previewProfile.affiliation}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.birthday && (
                        <div className="flex items-start gap-3">
                          <Cake className="w-5 h-5 text-pink-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">誕生日</p>
                            <p className="text-gray-800">{previewProfile.birthday}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.debut && (
                        <div className="flex items-start gap-3">
                          <Calendar className="w-5 h-5 text-blue-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">デビュー日</p>
                            <p className="text-gray-800">{previewProfile.debut}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.activityHistory && (
                        <div className="flex items-start gap-3">
                          <History className="w-5 h-5 text-purple-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">活動歴</p>
                            <p className="text-gray-800">{previewProfile.activityHistory}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.activityGenre && (
                        <div className="flex items-start gap-3">
                          <Sparkles className="w-5 h-5 text-yellow-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">活動ジャンル</p>
                            <p className="text-gray-800">{previewProfile.activityGenre}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.bloodType && (
                        <div className="flex items-start gap-3">
                          <Droplet className="w-5 h-5 text-red-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">血液型</p>
                            <p className="text-gray-800">{previewProfile.bloodType}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.height && (
                        <div className="flex items-start gap-3">
                          <Ruler className="w-5 h-5 text-green-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">身長</p>
                            <p className="text-gray-800">{previewProfile.height}</p>
                          </div>
                        </div>
                      )}
                    </div>
                  </div>

                  {/* 詳細情報 */}
                  <div>
                    <h3 className="text-blue-900 mb-3">詳細情報</h3>
                    <div className="space-y-3">
                      {previewProfile.favoriteThings && (
                        <div className="flex items-start gap-3">
                          <ThumbsUp className="w-5 h-5 text-green-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">好きなもの</p>
                            <p className="text-gray-800">{previewProfile.favoriteThings}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.dislikedThings && (
                        <div className="flex items-start gap-3">
                          <ThumbsDown className="w-5 h-5 text-red-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">苦手なもの</p>
                            <p className="text-gray-800">{previewProfile.dislikedThings}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.hobby && (
                        <div className="flex items-start gap-3">
                          <Heart className="w-5 h-5 text-pink-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">趣味・特技</p>
                            <p className="text-gray-800">{previewProfile.hobby}</p>
                          </div>
                        </div>
                      )}
                      {previewProfile.dream && (
                        <div className="flex items-start gap-3">
                          <Target className="w-5 h-5 text-yellow-500 mt-0.5 flex-shrink-0" />
                          <div>
                            <p className="text-sm text-gray-500">将来の夢</p>
                            <p className="text-gray-800">{previewProfile.dream}</p>
                          </div>
                        </div>
                      )}
                    </div>
                  </div>

                  {/* メッセージ */}
                  {previewProfile.message && (
                    <div>
                      <h3 className="text-blue-900 mb-3 flex items-center gap-2">
                        <MessageCircle className="w-5 h-5" />
                        メッセージ
                      </h3>
                      <Card className="bg-blue-50/50 border-blue-200 p-4">
                        <p className="text-gray-800 whitespace-pre-wrap">{previewProfile.message}</p>
                      </Card>
                    </div>
                  )}
                </div>
              </div>

              {/* 自由記入欄（マークダウン） */}
              {previewProfile.freeDescription && (
                <div className="mt-8 pt-8 border-t-2 border-blue-200">
                  <h3 className="text-blue-900 mb-4">プロフィール詳細</h3>
                  <Card className="bg-white border-blue-200 p-6">
                    <div className="prose prose-sm max-w-none prose-headings:text-blue-900 prose-a:text-blue-600">
                      <ReactMarkdown>{previewProfile.freeDescription}</ReactMarkdown>
                    </div>
                  </Card>
                </div>
              )}
            </div>
          </Card>

          {/* ボタン */}
          <div className="flex flex-col sm:flex-row gap-4 justify-center">
            <Button
              type="button"
              variant="outline"
              onClick={() => setIsConfirmMode(false)}
              disabled={saving}
              className="border-2 border-gray-300 hover:bg-gray-50 px-8 py-3 text-lg"
            >
              <ArrowLeft className="w-5 h-5 mr-2" />
              入力画面に戻る
            </Button>
            <Button
              type="button"
              onClick={handleSave}
              disabled={saving}
              className="bg-blue-600 hover:bg-blue-700 px-8 py-3 text-lg"
            >
              <Save className="w-5 h-5 mr-2" />
              保存する
            </Button>
          </div>

          {saveError && <p role="alert" className="text-red-700">{saveError}</p>}
          <div className="rounded border p-4 space-y-2">
            <p>URL用ID: {formData.profileUrlId || '自動採番'}</p>
            <p>活動状態: {options.activityStatuses.find(o=>o.value===formData.activityStatusKey)?.label}</p>
            <p>画像の表示順（先頭がサムネイル）</p>
            <div className="flex flex-wrap gap-2">{images.map((im,i)=><img key={i} src={im.dataUrl || im.url} alt={`表示順位 ${i+1}`} className="w-20 h-20 object-cover" />)}</div>
          </div>
          {/* 下部広告 */}
          {adConfig.newProfileBottom && (
            <AdBanner position="new-profile-bottom" variant="horizontal" />
          )}
        </div>
      </div>
    );
  }

  // 入力フォーム画面
  return (
    // <div className="min-h-[calc(100vh-80px)] bg-gradient-to-b from-blue-50 to-white p-4 md:p-6">
      <div className="max-w-4xl mx-auto space-y-6">
        {/* 上部広告 */}
        {adConfig.newProfileTop && (
          <AdBanner position="new-profile-form-top" variant="horizontal" />
        )}

        <form onSubmit={handleConfirm} className="space-y-6">
          <section className="bg-white border-2 border-blue-200 rounded-lg p-6 space-y-4">
            <h3>プロフィール画像（{images.length}/{options.imageLimit}枚）</h3>
            <p className="text-sm">表示順位が1番の画像を一覧のサムネイルに使います。PNG・JPEG・WebP、1枚5MBまで。</p>
            <Label htmlFor="imageFile">画像を追加</Label>
            <input id="imageFile" type="file" multiple accept="image/png,image/jpeg,image/webp" disabled={readingImages} onChange={handleImageUpload} />
            {images.map((item,index) => <div key={index} className="flex items-center gap-3">
              <img src={item.dataUrl || item.url} alt={`表示順位 ${index+1}`} className="w-20 h-20 object-cover rounded" />
              <span>表示順位 {index+1}</span>
              <Button type="button" variant="outline" disabled={readingImages || index===0} onClick={()=>moveImage(index,-1)}>前へ</Button>
              <Button type="button" variant="outline" disabled={readingImages || index===images.length-1} onClick={()=>moveImage(index,1)}>後へ</Button>
              <Button type="button" variant="outline" disabled={readingImages} onClick={()=>setImages(images.filter((_,i)=>i!==index))}>削除</Button>
            </div>)}
          </section>

          {/* 中部広告1 */}
          {adConfig.newProfileMiddle1 && (
            <AdBanner position="new-profile-form-middle-1" variant="horizontal" />
          )}

          {/* 基本情報 */}
          <div className="bg-white border-2 border-blue-200 rounded-lg p-6 shadow-md">
            <h3 className="text-blue-900 mb-4 flex items-center gap-2">
              <User className="w-5 h-5" />
              基本情報
            </h3>
            
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              <div className="space-y-2 md:col-span-2">
                <Label htmlFor="name" className="text-blue-900">
                  名前 <span className="text-red-500">*</span>
                </Label>
                <Input
                  id="name"
                  required
                  value={formData.name}
                  onChange={(e) => handleChange('name', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: 星空みらい"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="nickname" className="text-blue-900">
                  ニックネーム
                </Label>
                <Input
                  id="nickname"
                  value={formData.nickname}
                  onChange={(e) => handleChange('nickname', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: みらいちゃん"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="affiliation" className="text-blue-900">
                  所属
                </Label>
                <Input
                  id="affiliation"
                  value={formData.affiliation}
                  onChange={(e) => handleChange('affiliation', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: スターライトプロダクション"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="birthday" className="text-blue-900">
                  誕生日
                </Label>
                <select id="birthday" value={formData.birthdayType} onChange={e=>handleChange('birthdayType',e.target.value)} className="w-full border rounded p-2">
                  <option value="">未設定</option><option value="date">年月日</option><option value="free_text">自由記入</option>
                </select>
                {formData.birthdayType === 'date' && <Input aria-label="誕生日の年月日" type="date" required value={formData.birthdayDate} onChange={e=>handleChange('birthdayDate',e.target.value)} />}
                {formData.birthdayType === 'free_text' && <Input aria-label="誕生日の自由記入" required maxLength={32} value={formData.birthdayText} onChange={e=>handleChange('birthdayText',e.target.value)} />}
              </div>

              <div className="space-y-2">
                <Label htmlFor="debut" className="text-blue-900">
                  デビュー日
                </Label>
                <Input
                  id="debut"
                  type="date"
                  value={formData.debut}
                  onChange={(e) => handleChange('debut', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: 2023年4月"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="profileUrlId">URL用ID</Label>
                <Input id="profileUrlId" value={formData.profileUrlId} maxLength={30} required={!!initialData} onChange={e=>handleChange('profileUrlId',e.target.value)} placeholder="空欄なら自動採番" />
                <p className="text-xs">英数字と _ - . ·、最大30文字。大文字・小文字を区別します。変更前のURLは使えなくなります。</p>
              </div>
              <div className="space-y-2">
                <Label htmlFor="activityStatusKey">活動状態</Label>
                <select id="activityStatusKey" className="w-full border rounded p-2" value={formData.activityStatusKey} onChange={e=>handleChange('activityStatusKey',e.target.value)}>
                  {options.activityStatuses.map(o=><option key={o.value} value={o.value}>{o.label}</option>)}
                </select>
              </div>
              <div className="space-y-2">
                <Label htmlFor="activityGenre" className="text-blue-900">
                  活動ジャンル
                </Label>
                <Input
                  id="activityGenre"
                  value={formData.activityGenre}
                  onChange={(e) => handleChange('activityGenre', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: ゲーム実況"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="bloodType" className="text-blue-900">
                  血液型
                </Label>
                <Input
                  id="bloodType"
                  value={formData.bloodType}
                  onChange={(e) => handleChange('bloodType', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: A型"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="height" className="text-blue-900">
                  身長
                </Label>
                <Input
                  id="height"
                  value={formData.height}
                  onChange={(e) => handleChange('height', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: 158cm"
                />
              </div>

              <div className="space-y-2 md:col-span-2">
                <Label htmlFor="tags" className="text-blue-900">
                  タグ（カンマ区切り）
                </Label>
                <Input
                  id="tags"
                  value={formData.tags}
                  onChange={(e) => handleChange('tags', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: ゲーム実況, 歌ってみた, お絵かき"
                />
              </div>
            </div>
          </div>

          {/* SNSリンク */}
          <div className="bg-white border-2 border-blue-200 rounded-lg p-6 shadow-md">
            <h3 className="text-blue-900 mb-4 flex items-center gap-2">
              <Link className="w-5 h-5" />
              SNS・リンク
            </h3>
            <SnsLinksEditor options={[{value:"none",label:"（アイコンなし）"},...options.snsOptions.map(o=>({...o,value:o.value === "twicas" ? "twitcasting" : o.value}))]} links={snsLinks} onChange={setSnsLinks} />
          </div>

          {/* 動画リンク */}
          <div className="bg-white border-2 border-blue-200 rounded-lg p-6 shadow-md">
            <h3 className="text-blue-900 mb-4 flex items-center gap-2">
              <Video className="w-5 h-5" />
              動画リンク
              <span className="text-sm text-gray-500">（最大12個）</span>
            </h3>
            
            <div className="space-y-4">
              {videoUrls.map((url, index) => (
                <div key={index} className="space-y-2">
                  <Label htmlFor={`videoUrl-${index}`} className="text-blue-900 flex items-center gap-2">
                    <Video className="w-4 h-4 text-blue-600" />
                    動画リンク {index + 1}
                  </Label>
                  <div className="flex items-center gap-2">
                    <Input
                      id={`videoUrl-${index}`}
                      value={url}
                      onChange={(e) => handleVideoUrlChange(index, e.target.value)}
                      className="border-blue-200 focus:border-blue-400 bg-blue-50/30 flex-1"
                      placeholder="https://www.youtube.com/watch?v=... または https://www.youtube.com/embed/..."
                    />
                    <Button
                      type="button"
                      variant="outline"
                      size="sm"
                      onClick={() => handleRemoveVideoUrl(index)}
                      className="border-red-300 text-red-600 hover:bg-red-50"
                    >
                      <X className="w-4 h-4" />
                    </Button>
                  </div>
                </div>
              ))}
              {videoUrls.length < 12 && (
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={handleAddVideoUrl}
                  className="border-blue-300 hover:bg-blue-50"
                >
                  <Plus className="w-4 h-4 mr-2" />
                  動画リンクを追加 ({videoUrls.length}/12)
                </Button>
              )}
              {videoUrls.length >= 12 && (
                <p className="text-sm text-gray-500">最大数（12個）に達しました</p>
              )}
            </div>
          </div>

          {/* 中部広告2 */}
          {adConfig.newProfileMiddle2 && (
            <AdBanner position="new-profile-form-middle-2" variant="horizontal" />
          )}

          {/* 詳細情報 */}
          <div className="bg-white border-2 border-blue-200 rounded-lg p-6 shadow-md">
            <h3 className="text-blue-900 mb-4">詳細情報</h3>
            
            <div className="space-y-4">
              <div className="space-y-2">
                <Label htmlFor="oneWord" className="text-blue-900">
                  ひとこと
                </Label>
                <Input
                  id="oneWord"
                  value={formData.oneWord}
                  onChange={(e) => handleChange('oneWord', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: みんなと一緒に楽しい時間を過ごしたいな～！"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="catchphrase" className="text-blue-900">
                  キャッチフレーズ
                </Label>
                <Input
                  id="catchphrase"
                  value={formData.catchphrase}
                  onChange={(e) => handleChange('catchphrase', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: みんなに元気を届けるVTuber！"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="favoriteThings" className="text-blue-900">
                  好きなもの
                </Label>
                <Input
                  id="favoriteThings"
                  value={formData.favoriteThings}
                  onChange={(e) => handleChange('favoriteThings', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: ゲーム、歌うこと、甘いもの"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="dislikedThings" className="text-blue-900">
                  苦手なもの
                </Label>
                <Input
                  id="dislikedThings"
                  value={formData.dislikedThings}
                  onChange={(e) => handleChange('dislikedThings', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: 虫、ホラー"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="hobby" className="text-blue-900">
                  趣味・特技
                </Label>
                <Input
                  id="hobby"
                  value={formData.hobby}
                  onChange={(e) => handleChange('hobby', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: イラスト、ピアノ"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="dream" className="text-blue-900">
                  将来の夢
                </Label>
                <Input
                  id="dream"
                  value={formData.dream}
                  onChange={(e) => handleChange('dream', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30"
                  placeholder="例: たくさんの人を笑顔にしたい"
                />
              </div>

              <div className="space-y-2">
                <Label htmlFor="message" className="text-blue-900">
                  メッセージ
                </Label>
                <Textarea
                  id="message"
                  value={formData.message}
                  onChange={(e) => handleChange('message', e.target.value)}
                  className="border-blue-200 focus:border-blue-400 bg-blue-50/30 min-h-[100px]"
                  placeholder="例: いつも応援ありがとうございます！一緒に楽しい時間を過ごしましょう！"
                />
              </div>
            </div>
          </div>

          {/* 自由記入欄 */}
          <div className="bg-white border-2 border-blue-200 rounded-lg p-6 shadow-md">
            <div className="flex items-center justify-between mb-4">
              <h3 className="text-blue-900">プロフィール詳細（マークダウン対応）</h3>
              <Button
                type="button"
                variant="outline"
                size="sm"
                onClick={() => setShowMarkdownPreview(!showMarkdownPreview)}
                className="border-blue-300"
              >
                {showMarkdownPreview ? (
                  <>
                    <EyeOff className="w-4 h-4 mr-2" />
                    編集
                  </>
                ) : (
                  <>
                    <Eye className="w-4 h-4 mr-2" />
                    プレビュー
                  </>
                )}
              </Button>
            </div>

            {showMarkdownPreview ? (
              <div className="prose prose-sm max-w-none p-4 border-2 border-blue-200 rounded-lg bg-blue-50/30 min-h-[300px]">
                <ReactMarkdown>{formData.freeDescription || '*プレビューがここに表示されます*'}</ReactMarkdown>
              </div>
            ) : (
              <Textarea
                value={formData.freeDescription}
                onChange={(e) => handleChange('freeDescription', e.target.value)}
                className="border-blue-200 focus:border-blue-400 bg-blue-50/30 min-h-[300px] font-mono text-sm"
                placeholder="マークダウン形式で自由に記入できます&#10;&#10;例:&#10;## 自己紹介&#10;はじめまして！〇〇です。&#10;&#10;### 好きなゲーム&#10;- ゲーム1&#10;- ゲーム2&#10;&#10;**太字** *斜体* など使えます"
              />
            )}
          </div>

          {/* ボタン */}
          <div className="flex flex-col sm:flex-row gap-4 justify-end">
            <Button
              type="button"
              variant="outline"
              onClick={onCancel}
              className="border-2 border-gray-300 hover:bg-gray-50"
            >
              <X className="w-4 h-4 mr-2" />
              キャンセル
            </Button>
            <Button
              type="submit" disabled={readingImages}
              className="bg-blue-600 hover:bg-blue-700"
            >
              <CheckCircle className="w-4 h-4 mr-2" />
              確認画面へ
            </Button>
          </div>
        </form>

        {/* 下部広告 */}
        {adConfig.newProfileBottom && (
          <AdBanner position="new-profile-form-bottom" variant="horizontal" />
        )}
      </div>
    // </div>
  );
}