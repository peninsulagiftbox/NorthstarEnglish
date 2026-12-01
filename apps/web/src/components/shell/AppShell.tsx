'use client';
import Link from 'next/link';
import { currentAccount, setAccount } from '@/lib/persistence/account';
import { usePathname } from 'next/navigation';
import { useEffect, useRef, useState } from 'react';
import { useRouter } from 'next/navigation';
import type { ReactNode } from 'react';
import { getResume } from '@/lib/api/catalog';
import { lessonHref } from '@/lib/state/context';
const navigation = [['/dashboard', '▣', '学习首页'], ['/courses', '▤', '课程中心'], ['/review', '◇', '智能复习'], ['/reports', '▥', '学习报告'], ['/settings', '⚙', '个人设置']];
export function AppShell({ children }: { children: ReactNode }) {
  const path = usePathname();
  const router = useRouter();
  const content = useRef<HTMLDivElement>(null);
  useEffect(() => { content.current?.scrollTo({ top: 0 }); }, [path]);
  const [current, setCurrent] = useState('/courses');
  const [authenticated, setAuthenticated] = useState(path === '/login');
  useEffect(() => {
    let active = true;
    fetch('/api/v1/auth/session', { cache: 'no-store' }).then(async response => {
      if (!active) return;
      if (response.ok) {
        const account = await response.json();
        if (!active) return;
        if (currentAccount() && currentAccount() !== account.id) { window.location.reload(); return; }
        setAccount(account.id);
        setAuthenticated(true);
        if (path === '/login') router.replace('/dashboard');
        getResume().then(r => { if (active) setCurrent(r ? lessonHref(r) : '/courses'); }).catch(() => {});
      } else if (path !== '/login') router.replace('/login');
      else setAuthenticated(true);
    }).catch(() => { if (active && path !== '/login') router.replace('/login'); });
    return () => { active = false; };
  }, [path, router]);
  async function logout() {
    try { await fetch('/api/v1/auth/logout', { method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Northstar-Request': 'local-workspace' } }); }
    finally { window.location.replace('/login'); }
  }
  if (path === '/login') return <>{children}</>;
  if (!authenticated) return <div className="app-loading" role="status">正在验证账户…</div>;
  const title = navigation.find(n => n[0] === path)?.[2] ?? '课文精学';
  return <div className="app-shell"><a className="skip-link" href="#main-content">跳到主要内容</a>
    <aside className="sidebar"><Link className="brand" href="/dashboard"><span className="brand-mark">N</span><span>Northstar<small>ENGLISH LAB</small></span></Link>
      <p className="nav-label">LEARNING SPACE</p><nav aria-label="主导航">{navigation.map(([href, icon, label]) => <Link key={href} href={href} className={path === href ? 'nav-active' : ''} aria-current={path === href ? 'page' : undefined}><span aria-hidden="true">{icon}</span>{label}</Link>)}</nav>
      <div className="classroom"><p className="nav-label">MY CLASSROOM</p><Link className={path.startsWith('/lesson/') ? 'nav-active' : ''} href={current} aria-current={path.startsWith('/lesson/') ? 'page' : undefined}>◎　当前学习课程</Link></div>
      <div className="sidebar-note"><strong>🌱 坚持每次一点点</strong><p>从一句真实的表达开始。<br />浏览与草稿不计练习完成。</p><small>个人使用 · 本地数据<br />原创内容 · 授权待审查</small></div></aside>
    <div className="main-shell" ref={content}><header className="topbar"><span>LEARNING / <strong>{title}</strong></span><span className="topbar-actions"><span className="local-badge">● 测试服</span><button type="button" onClick={logout}>退出登录</button></span></header><main id="main-content">{children}</main></div>
  </div>;
}
