"use client";

import { useCallback, useEffect, useState, type FormEvent } from "react";
import { ArrowRight, Eye, EyeOff, Moon, Sun } from "lucide-react";
import { api, messages, SessionExpired, type Profile } from "./model";
import { Brand, Scene } from "./scene";
import Workspace from "./workspace";

// Kiểm tra phiên từ cookie trước khi dựng workspace. Không lưu token Google hay JWT trong localStorage.
export default function Home() {
  const [user, setUser] = useState<Profile | null>(null);
  const [mode, setMode] = useState<"login" | "register">("login");
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [visible, setVisible] = useState(false);
  const [dark, setDark] = useState(false);

  useEffect(() => {
    const controller = new AbortController();
    const url = new URL(window.location.href);
    const reason = url.searchParams.get("loginError");
    api<Profile>("/users/me", "GET", undefined, controller.signal)
      .then(({ data }) => setUser(data))
      .catch((error) => {
        if (!(error instanceof SessionExpired) && !controller.signal.aborted) setMessage(error.message);
      })
      .finally(() => {
        if (controller.signal.aborted) return;
        if (reason) {
          setMessage(messages.get(reason) ?? "Đăng nhập chưa thành công.");
          url.searchParams.delete("loginError");
          window.history.replaceState(window.history.state, "", url);
        }
        setDark(localStorage.getItem("todart-theme") === "dark");
        setLoading(false);
      });
    return () => controller.abort();
  }, []);

  const signOut = useCallback((expired: boolean) => {
    setUser(null);
    setMode("login");
    setVisible(false);
    setMessage(expired ? messages.get("EXPIRED")! : "");
  }, []);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = Object.fromEntries(new FormData(event.currentTarget));
    setBusy(true);
    setMessage("");
    try {
      const { data } = await api<{ user: Profile }>("/auth/" + mode + "?session=cookie", "POST", form);
      setUser(data.user);
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "Không thể kết nối tới máy chủ.");
    } finally {
      setBusy(false);
    }
  }

  const register = mode === "register";
  const toggle = <button className="icon theme-switch" aria-label={dark ? "Giao diện sáng" : "Giao diện tối"}
    title={dark ? "Giao diện sáng" : "Giao diện tối"} onClick={() => {
      localStorage.setItem("todart-theme", dark ? "light" : "dark");
      setDark(!dark);
    }}>{dark ? <Sun /> : <Moon />}</button>;

  return <div className={dark ? "app dark" : "app"}>
    {loading ? <div className="splash"><Brand /></div> : user ?
      <Workspace key={user.id} user={user} onProfile={setUser} signOut={signOut} theme={toggle} /> :
      <main className="auth">
        <section className="welcome">
          <Brand />
          <div className="welcome-copy">
            <h1>Mỗi ngày,<br/>một bước tiến.</h1>
            <p>Sắp xếp công việc, lên kế hoạch cho tuần mới và theo dõi từng việc đã hoàn thành.</p>
          </div>
          <Scene />
        </section>
        <section className="auth-panel">
          {toggle}
          <div>
            <Brand />
            <h2>{register ? "Tạo tài khoản" : "Chào mừng trở lại"}</h2>
            <p>{register ? "Bắt đầu kế hoạch đầu tiên của bạn." : "Đăng nhập để tiếp tục với Todart."}</p>
            <a className="button google" href="/api/auth/signin/google">
              <svg viewBox="0 0 24 24" aria-hidden="true">
                <path fill="#4285F4" d="M22.6 12.3q0-1.2-.2-2.2H12v4.3h6a5 5 0 0 1-2.2 3.3v2.8h3.6q3.2-2.9 3.2-8.2"/>
                <path fill="#34A853" d="M12 23q4.5 0 7.4-2.5l-3.6-2.8a6.6 6.6 0 0 1-10-3.5H2v2.9A11 11 0 0 0 12 23"/>
                <path fill="#FBBC05" d="M5.8 14.2a7 7 0 0 1 0-4.4V7H2a11 11 0 0 0 0 10.1z"/>
                <path fill="#EA4335" d="M12 5.3q2.6 0 4.5 1.8l3.2-3.2A11 11 0 0 0 2 7l3.8 2.8A6.6 6.6 0 0 1 12 5.3"/>
              </svg>Tiếp tục với Google
            </a>
            <div className="divider">hoặc</div>
            <form className="stack" key={mode} onSubmit={submit}>
              {register && <label>Tên hiển thị<input name="name" required maxLength={80} placeholder="Tên của bạn" /></label>}
              <label>Email<input name="email" type="email" autoComplete="email" required placeholder="ban@example.com" /></label>
              <label>Mật khẩu<span className="password">
                <input name="password" type={visible ? "text" : "password"} autoComplete={register ? "new-password" : "current-password"}
                  required minLength={8} maxLength={128} placeholder="Ít nhất 8 ký tự" />
                <button type="button" className="icon" aria-label={visible ? "Ẩn mật khẩu" : "Hiện mật khẩu"} onClick={() => setVisible(!visible)}>
                  {visible ? <EyeOff /> : <Eye />}
                </button>
              </span></label>
              {message && <p role="alert">{message}</p>}
              <button className="primary" disabled={busy}>{busy ? "Đang xử lý…" : register ? "Đăng ký" : "Đăng nhập"}<ArrowRight /></button>
            </form>
            <div className="switch-mode">{register ? "Đã có tài khoản?" : "Chưa có tài khoản?"}{" "}
              <button className="link" disabled={busy} onClick={() => {
                setMode(register ? "login" : "register");
                setVisible(false);
                setMessage("");
              }}>{register ? "Đăng nhập" : "Đăng ký ngay"}</button>
            </div>
          </div>
        </section>
      </main>}
  </div>;
}
