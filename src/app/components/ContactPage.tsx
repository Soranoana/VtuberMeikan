import { apiRequest, useApp } from '../context/AppContext';
import { useState, useRef } from 'react';
import { Input } from './ui/input';
import { Textarea } from './ui/textarea';
import { Button } from './ui/button';
import { Mail, Send } from 'lucide-react';
import { AdBanner } from './AdBanner';
import { adConfig } from '../config/adConfig';

export function ContactPage() {
  const {options,loading} = useApp();
  const [saving,setSaving] = useState(false);
  const [error,setError] = useState('');
  const request=useRef(false);
  const [email, setEmail] = useState('');
  const [subject, setSubject] = useState('');
  const [message, setMessage] = useState('');
  const [isSubmitted, setIsSubmitted] = useState(false);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if(request.current || !options.canWrite) return;
    request.current=true;setSaving(true);setError('');
    try {
      await apiRequest('/api/contact','POST',{email,subject,message});
      setIsSubmitted(true);
    } catch(error) {setError(error instanceof Error ? error.message : 'お問い合わせを保存できませんでした。');}
    finally {request.current=false;setSaving(false);}
  };

  return (
    <div className="min-h-[calc(100vh-80px)] flex items-center justify-center">
      <div className="w-full space-y-4">
        {/* 上部広告 */}
        {adConfig.contactTop && (
          <AdBanner position="contact-top" variant="vertical" />
        )}

        <div className="bg-[var(--shell-paper)] border-2 border-[var(--shell-line)] rounded-lg shadow-lg p-8">
          <div className="text-center mb-8">
            <div className="flex items-center justify-center gap-2 mb-2">
              <Mail className="w-6 h-6 text-[var(--shell-brown)]" />
              <h2 className="text-[var(--shell-brown)]">お問い合わせ</h2>
            </div>
            <p className="text-sm text-[var(--shell-ink)]">
              ご質問やご意見がございましたら、お気軽にお問い合わせください
            </p>
          </div>

          {isSubmitted ? (
            <div className="bg-[#E8F5E9] border-2 border-[#81C784] rounded-lg p-6 text-center">
              <div className="flex items-center justify-center gap-2 mb-2">
                <Send className="w-5 h-5 text-[#4CAF50]" />
                <p className="text-[#2E7D32]">お問い合わせを開発用DBに保存しました</p>
              </div>
              <p className="text-sm text-[#558B2F]">
                ローカル開発用の受付です。メール通知・返信は行いません。
              </p>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="space-y-6">
              <p role="status" className="text-sm">{loading ? '設定を読み込み中...' : options.canWrite ? 'ローカル開発用の受付です。メールは送信されません。' : 'この環境ではお問い合わせを受け付けていません。'}</p>
              {error && <p role="alert" className="text-red-600">{error}</p>}
              {/* メールアドレス */}
              <div>
                <label htmlFor="contact-email" className="block text-sm text-[var(--shell-brown)] mb-2">
                  メールアドレス <span className="text-red-500">*</span>
                </label>
                <Input
                  id="contact-email"
                  disabled={saving || !options.canWrite}
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="example@email.com"
                  required
                  className="w-full bg-white border-[var(--shell-line)] focus:border-[var(--shell-brown)] focus:ring-[var(--shell-brown)]"
                />
                <p className="mt-1 text-xs text-[var(--shell-ink)]">
                  ご返信先のメールアドレスを入力してください
                </p>
              </div>

              {/* 件名 */}
              <div>
                <label htmlFor="contact-subject" className="block text-sm text-[var(--shell-brown)] mb-2">
                  件名 <span className="text-red-500">*</span>
                </label>
                <Input
                  id="contact-subject"
                  disabled={saving || !options.canWrite}
                  type="text"
                  value={subject}
                  onChange={(e) => setSubject(e.target.value)}
                  placeholder="お問い合わせの件名を入力してください"
                  required
                  className="w-full bg-white border-[var(--shell-line)] focus:border-[var(--shell-brown)] focus:ring-[var(--shell-brown)]"
                />
              </div>

              {/* 問い合わせ内容 */}
              <div>
                <label htmlFor="contact-message" className="block text-sm text-[var(--shell-brown)] mb-2">
                  問い合わせ内容 <span className="text-red-500">*</span>
                </label>
                <Textarea
                  id="contact-message"
                  disabled={saving || !options.canWrite}
                  value={message}
                  onChange={(e) => setMessage(e.target.value)}
                  placeholder="お問い合わせ内容を詳しくご記入ください"
                  required
                  rows={8}
                  className="w-full bg-white border-[var(--shell-line)] focus:border-[var(--shell-brown)] focus:ring-[var(--shell-brown)] resize-none"
                />
                <p className="mt-1 text-xs text-[var(--shell-ink)]">
                  できるだけ詳しくご記入いただけますと、スムーズな対応が可能です
                </p>
              </div>

              {/* 送信ボタン */}
              <div className="flex gap-4">
                <Button
                  type="submit"
                  className="flex-1 bg-[var(--shell-brown)] hover:bg-[var(--shell-deep)] text-white flex items-center justify-center gap-2"
                  disabled={saving || !options.canWrite || !email.trim() || !subject.trim() || !message.trim()}
                >
                  <Send className="w-4 h-4" />
                  {saving ? '保存中...' : '送信する'}
                </Button>
              </div>
            </form>
          )}

          {/* 注意事項 */}
          <div className="mt-8 pt-6 border-t-2 border-[var(--shell-line)]">
            <h3 className="text-sm text-[var(--shell-brown)] mb-3">ご注意事項</h3>
            <ul className="space-y-2 text-xs text-[var(--shell-ink)]">
              <li className="flex items-start gap-2">
                <span className="text-[var(--shell-brown)] mt-0.5">•</span>
                <span>お問い合わせ内容によっては、回答までにお時間をいただく場合がございます</span>
              </li>
              <li className="flex items-start gap-2">
                <span className="text-[var(--shell-brown)] mt-0.5">•</span>
                <span>土日祝日のお問い合わせは、翌営業日以降の対応となります</span>
              </li>
              <li className="flex items-start gap-2">
                <span className="text-[var(--shell-brown)] mt-0.5">•</span>
                <span>お問い合わせの内容によっては、回答できない場合がございます</span>
              </li>
            </ul>
          </div>
        </div>

        {/* 下部広告 */}
        {adConfig.contactBottom && (
          <AdBanner position="contact-bottom" variant="vertical" />
        )}
      </div>
    </div>
  );
}