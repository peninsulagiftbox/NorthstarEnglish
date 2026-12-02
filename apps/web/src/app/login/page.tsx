'use client';

import Link from 'next/link';
import { FormEvent, useState } from 'react';
import { useRouter } from 'next/navigation';

type Mode = 'login' | 'register';

export default function LoginPage() {
  const router = useRouter();
  const [mode, setMode] = useState<Mode>('login');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [displayName, setDisplayName] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true); setError('');
    try {
      const response = await fetch(`/api/v1/auth/${mode === 'register' ? 'register' : 'login'}`, {
        method: 'POST', headers: { 'Content-Type': 'application/json', 'X-Northstar-Request': 'local-workspace' },
        credentials: 'same-origin',
        body: JSON.stringify(mode === 'register' ? { email, password, displayName } : { email, password }),
      });
      if (!response.ok) {
        const problem = await response.json().catch(() => null);
        throw new Error(problem?.detail || (response.status === 409 ? '该邮箱已注册。' : '邮箱或密码不正确。'));
      }
      router.replace('/dashboard');
    } catch (reason) {
      setError(reason instanceof Error ? reason.message : '暂时无法完成操作，请稍后重试。');
    } finally { setBusy(false); }
  }

  return <main className="login-page">
    <section className="login-story" aria-labelledby="login-heading">
      <Link className="login-brand" href="/login" aria-label="Northstar English 首页">
        <span className="brand-mark">N</span><span>Northstar<small>ENGLISH LAB</small></span>
      </Link>
      <div className="login-story-copy">
        <p className="eyebrow">A LITTLE, EVERY DAY</p>
        <h1 id="login-heading">让每一次练习，<br />都成为进步的证据。</h1>
        <p>从一句真实的表达开始。听、读、写、复习，慢慢把英语变成自己的语言。</p>
      </div>
      <div className="login-lesson-preview" aria-label="原创课程示例">
        <div className="preview-topline"><span className="preview-dot" /> ORIGINAL LESSON <span>01 / 10</span></div>
        <p className="preview-label">TODAY&apos;S FIRST SENTENCE</p>
        <blockquote>“Good morning.<br />Is this the community garden?”</blockquote>
        <div className="preview-bottom"><span className="preview-play" aria-hidden="true">▶</span><span>听一句，再试着说出来</span><span className="preview-wave" aria-hidden="true"><i /><i /><i /><i /><i /><i /><i /><i /><i /></span></div>
      </div>
      <p className="login-story-footer">原创课程 · 本地预置讲解 · 不虚构能力评分</p>
      <span className="login-orbit login-orbit-one" aria-hidden="true" /><span className="login-orbit login-orbit-two" aria-hidden="true" />
    </section>

    <section className="login-entry" aria-labelledby="welcome-heading">
      <div className="login-entry-inner">
        <span className="login-leaf" aria-hidden="true">✳</span>
        <p className="eyebrow">YOUR PERSONAL LEARNING SPACE</p>
        <h2 id="welcome-heading">{mode === 'login' ? '欢迎回来' : '创建学习账户'}</h2>
        <p className="login-entry-intro">{mode === 'login' ? '登录后继续今天的学习。' : '注册后，你的学习记录将归属于自己的账户。'}</p>
        <form className="auth-form" onSubmit={submit}>
          {mode === 'register' && <label>怎么称呼你<input autoComplete="name" maxLength={80} required value={displayName} onChange={e => setDisplayName(e.target.value)} /></label>}
          <label>邮箱<input type="email" autoComplete="email" maxLength={254} required value={email} onChange={e => setEmail(e.target.value)} /></label>
          <label>密码<input type="password" autoComplete={mode === 'register' ? 'new-password' : 'current-password'} minLength={mode === 'register' ? 12 : undefined} maxLength={72} required value={password} onChange={e => setPassword(e.target.value)} />{mode === 'register' && <small>至少 12 个字符</small>}</label>
          {error && <p className="auth-error" role="alert">{error}</p>}
          <button className="login-submit" type="submit" disabled={busy}>{busy ? '正在处理…' : mode === 'login' ? '登录学习空间' : '创建账户'} <span aria-hidden="true">→</span></button>
        </form>
        <div className="login-divider"><span>{mode === 'login' ? '还没有账户？' : '已经有账户？'}</span></div>
        <button className="auth-switch" type="button" onClick={() => { setMode(mode === 'login' ? 'register' : 'login'); setError(''); }}>
          {mode === 'login' ? '注册新账户' : '返回登录'}
        </button>
        <div className="login-local-note"><span aria-hidden="true">⌂</span><p><strong>账户与学习数据保存在本机服务</strong><br />当前为本地部署，不提供跨设备云同步。</p></div>
        <p className="login-privacy">内容与练习记录由你掌控。<Link href="/settings">了解本地数据设置</Link></p>
      </div>
      <footer className="login-entry-footer">NORTHSTAR ENGLISH <span>·</span> LEARN AT YOUR OWN PACE</footer>
    </section>
  </main>;
}
