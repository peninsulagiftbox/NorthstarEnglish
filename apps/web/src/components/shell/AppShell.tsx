'use client';
import Link from 'next/link';
import { currentAccount, setAccount } from '@/lib/persistence/account';
import { usePathname } from 'next/navigation';
import { useEffect, useRef, useState } from 'react';
import { useRouter } from 'next/navigation';
import type { ReactNode } from 'react';
import { getResume, request } from '@/lib/api/catalog';
import { ApiError } from '@/lib/api/client';
import { lessonHref } from '@/lib/state/context';
const navigation = [['/dashboard', '▣', '学习首页'], ['/courses', '▤', '课程中心'], ['/review', '◇', '智能复习'], ['/reports', '▥', '学习报告'], ['/settings', '⚙', '个人设置']];
export function AppShell({ children }: { children: ReactNode }) {
  const path = usePathname();
  const router = useRouter();
  const content = useRef<HTMLDivElement>(null);
  useEffect(() => { content.current?.scrollTo({ top: 0 }); }, [path]);
  const [current, setCurrent] = useState('/courses');
  const [authenticated, setAuthenticated] = useState(false);
  const [sessionError, setSessionError] = useState('');
  const [retry, setRetry] = useState(0);
  const [loggingOut, setLoggingOut] = useState(false);
  const [logoutError, setLogoutError] = useState('');
  useEffect(() => {
    let active = true;
    let check = 0;
    async function verify() {
      const attempt = ++check;
      try {
        const response = await fetch('/api/v1/auth/session', { cache: 'no-store', signal: AbortSignal.timeout(6000) });
        if (!active || attempt !== check) return;
        if (response.status === 401) {
          setAuthenticated(false);
          if (path !== '/login') window.location.replace('/login');
          return;
        }
        if (!response.ok) throw new Error('会话检查失败');
        const { id } = await response.json() as { id: string };
        if (!active || attempt !== check) return;
        if (currentAccount() && currentAccount() !== id) { window.location.reload(); return; }
        setAccount(id);
        setSessionError('');
        setAuthenticated(true);
        if (path === '/login') router.replace('/dashboard');
        else void getResume().then(r => { if (active && attempt === check) setCurrent(r ? lessonHref(r) : '/courses'); }).catch(() => {});
      } catch {
        if (active && attempt === check) setSessionError('暂时无法验证账户，请确认本地服务已启动后重试。');
      }
    }
    void verify();
    window.addEventListener('focus', verify);
    return () => { active = false; window.removeEventListener('focus', verify); };
  }, [path, retry, router]);
  async function logout() {
    setLoggingOut(true);
    setLogoutError('');
    try {
      await request('/auth/logout', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Northstar-Request': 'local-workspace' } });
      window.location.replace('/login');
    } catch (error) {
      if (error instanceof ApiError && error.status === 401) { window.location.replace('/login'); return; }
      setLogoutError(error instanceof Error ? error.message : '退出登录失败，请重试。');
      setLoggingOut(false);
    }
  }
  if (path === '/login') return <>{children}</>;
  const sessionMessage = sessionError && <p role="alert">{sessionError} <button type="button" onClick={() => setRetry(value => value + 1)}>重试会话验证</button></p>;
  if (!authenticated) return <div className="app-loading">{sessionMessage || <span role="status">正在验证账户…</span>}</div>;
  const title = navigation.find(n => n[0] === path)?.[2] ?? '课文精学';
  return <div className="app-shell"><a className="skip-link" href="#main-content">跳到主要内容</a>
    <aside className="sidebar"><Link className="brand" href="/dashboard"><span className="brand-mark">N</span><span>Northstar<small>ENGLISH LAB</small></span></Link>
      <p className="nav-label">LEARNING SPACE</p><nav aria-label="主导航">{navigation.map(([href, icon, label]) => <Link key={href} href={href} className={path === href ? 'nav-active' : ''} aria-current={path === href ? 'page' : undefined}><span aria-hidden="true">{icon}</span>{label}</Link>)}</nav>
      <div className="classroom"><p className="nav-label">MY CLASSROOM</p><Link className={path.startsWith('/lesson/') ? 'nav-active' : ''} href={current} aria-current={path.startsWith('/lesson/') ? 'page' : undefined}>◎　当前学习课程</Link></div>
      <div className="sidebar-note"><strong>🌱 坚持每次一点点</strong><p>从一句真实的表达开始。<br />浏览与草稿不计练习完成。</p><small>个人使用 · 本地数据<br />原创内容 · 授权待审查</small></div></aside>
    <div className="main-shell" ref={content}><header className="topbar"><span>LEARNING / <strong>{title}</strong></span><span className="topbar-actions"><span className="local-badge">● 测试服</span><button type="button" onClick={logout} disabled={loggingOut}>{loggingOut ? '正在退出…' : '退出登录'}</button></span></header><main id="main-content">{sessionMessage}{logoutError && <p role="alert">退出登录失败：{logoutError}</p>}{children}</main></div>
  </div>;
}
