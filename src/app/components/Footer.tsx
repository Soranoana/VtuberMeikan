import { Home, Search, Plus, Mail, Twitter, Github, Youtube } from 'lucide-react';
import { useRouter } from 'next/router';

export function Footer() {
  const router = useRouter();

  return (
    <footer className="bg-[var(--shell-paper)] border-t-2 border-[var(--shell-line)] mt-12">
      <div className="max-w-7xl mx-auto px-4 py-8 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-8">
          {/* 左側：サイトマップ */}
          <div>
            <h3 className="text-lg font-semibold text-[var(--shell-brown)] mb-4">サイトマップ</h3>
            <nav className="space-y-2">
              <button
                onClick={() => router.push('/')}
                className="flex items-center gap-2 text-[var(--shell-ink)] hover:text-[var(--shell-brown)] hover:bg-[var(--shell-hover)] transition-all duration-200 px-3 py-2 rounded-lg w-full text-left group"
              >
                <Home className="w-4 h-4 group-hover:scale-110 transition-transform" />
                <span className="group-hover:translate-x-1 transition-transform">トップ</span>
              </button>
              <button
                onClick={() => router.push('/search')}
                className="flex items-center gap-2 text-[var(--shell-ink)] hover:text-[var(--shell-brown)] hover:bg-[var(--shell-hover)] transition-all duration-200 px-3 py-2 rounded-lg w-full text-left group"
              >
                <Search className="w-4 h-4 group-hover:scale-110 transition-transform" />
                <span className="group-hover:translate-x-1 transition-transform">検索</span>
              </button>
              <button
                onClick={() => router.push('/new')}
                className="flex items-center gap-2 text-[var(--shell-ink)] hover:text-[var(--shell-brown)] hover:bg-[var(--shell-hover)] transition-all duration-200 px-3 py-2 rounded-lg w-full text-left group"
              >
                <Plus className="w-4 h-4 group-hover:scale-110 transition-transform" />
                <span className="group-hover:translate-x-1 transition-transform">新規Vtuber登録</span>
              </button>
              <button
                onClick={() => router.push('/contact')}
                className="flex items-center gap-2 text-[var(--shell-ink)] hover:text-[var(--shell-brown)] hover:bg-[var(--shell-hover)] transition-all duration-200 px-3 py-2 rounded-lg w-full text-left group"
              >
                <Mail className="w-4 h-4 group-hover:scale-110 transition-transform" />
                <span className="group-hover:translate-x-1 transition-transform">問い合わせ</span>
              </button>
            </nav>
          </div>

          {/* 右側：管理人情報 */}
          <div>
            <h3 className="text-lg font-semibold text-[var(--shell-brown)] mb-4">管理人情報</h3>
            <div className="space-y-3">
              <div className="flex items-center gap-3">
                <div className="w-12 h-12 rounded-full bg-gradient-to-br from-[var(--shell-brown)] to-[var(--shell-faded)] flex items-center justify-center text-white shadow-md">
                  管
                </div>
                <div>
                  <div className="text-[var(--shell-strong)] font-medium">プロフィール帳管理人</div>
                  <div className="text-sm text-[var(--shell-faded)]">VTuber応援隊</div>
                </div>
              </div>
              <p className="text-sm text-[var(--shell-ink)] leading-relaxed">
                VTuberさんの魅力を記録・共有するプロフィール帳です。みんなで素敵なVTuberさんを見つけましょう！
              </p>
              {/* ソーシャルリンク */}
              <div className="flex items-center gap-3 pt-2">
                <a
                  href="https://twitter.com/vtuber_profile"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="p-2 rounded-full bg-[var(--shell-tint)] hover:bg-[var(--shell-line)] transition-colors"
                  aria-label="Twitter"
                >
                  <Twitter className="w-5 h-5 text-[var(--shell-brown)]" />
                </a>
                <a
                  href="https://github.com/vtuber-profile"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="p-2 rounded-full bg-[var(--shell-tint)] hover:bg-[var(--shell-line)] transition-colors"
                  aria-label="GitHub"
                >
                  <Github className="w-5 h-5 text-[var(--shell-brown)]" />
                </a>
                <a
                  href="https://www.youtube.com/@vtuber-profile"
                  target="_blank"
                  rel="noopener noreferrer"
                  className="p-2 rounded-full bg-[var(--shell-tint)] hover:bg-[var(--shell-line)] transition-colors"
                  aria-label="YouTube"
                >
                  <Youtube className="w-5 h-5 text-[var(--shell-brown)]" />
                </a>
              </div>
            </div>
          </div>
        </div>

        {/* コピーライト */}
        <div className="mt-8 pt-6 border-t border-[var(--shell-line)] text-center text-sm text-[var(--shell-faded)]">
          <p>&copy; 2024 VTuberプロフィール帳. All rights reserved.</p>
        </div>
      </div>
    </footer>
  );
}
