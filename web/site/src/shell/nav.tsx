"use client";
import { ArrowLeft, ChevronDown, Ellipsis, House, Plus, Settings, Trophy, UserRound, X, type LucideIcon } from "lucide-react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef, type ReactNode } from "react";
import { useSession } from "../account/session";
import { languages, type CenterMenu, type Section } from "../centers/languages";
import { Mascot } from "../ui/state";

/** Trang chương, chặng và bài khóa mở từ Lộ trình, nên menu sáng mục Lộ trình. */
const useMenuPath = () => usePathname().replace(/^\/(en)\/chapters\/|^\/(ja)\/stages\/|^\/(zh)\/units\//, (_, en, ja, zh) => `/${en ?? ja ?? zh}/roadmap/`);

interface NavLinkProps { href: string; label: string; icon: LucideIcon | { glyph: string }; lang?: string; exact?: boolean; className?: string }

function NavLink({ href, label, icon: Icon, lang, exact, className = "nav-link" }: NavLinkProps) {
  const path = useMenuPath();
  const current = path === href || (!exact && path.startsWith(`${href}/`));
  return (
    <Link href={href} className={className} aria-current={current ? "page" : undefined} title={label}>
      {"glyph" in Icon ? <span className="nav-glyph" lang={lang} aria-hidden>{Icon.glyph}</span> : <Icon size={20} aria-hidden />}
      <span className="nav-label">{label}</span>
    </Link>
  );
}

function Avatar() {
  const { user } = useSession();
  return <Link href="/profile" className="avatar" aria-label={`Hồ sơ của ${user.displayName}`}>{initial(user.displayName)}</Link>;
}
export const initial = (name: string) => ([...name.trim()][0] ?? "?").toLocaleUpperCase("vi");

function Shell({ center, side, top, bottom, children }: { center?: string; side: ReactNode; top: ReactNode; bottom: ReactNode; children: ReactNode }) {
  return (
    <div className="shell" data-center={center}>
      <a href="#noi-dung" className="skip">Tới nội dung chính</a>
      <nav className="side" aria-label="Menu chính">{side}</nav>
      <div className="body">
        <header className="top">{top}<Avatar /></header>
        <main id="noi-dung" className="content" tabIndex={-1}>{children}</main>
      </div>
      <nav className="bottom" aria-label="Menu dưới">{bottom}</nav>
    </div>
  );
}

/** Khung của tầng tài khoản: Tổng quan, Thành tích, Hồ sơ, Cài đặt. */
export function AccountShell({ children }: { children: ReactNode }) {
  const { enrollments } = useSession();
  return (
    <Shell
      top={<Link href="/home" className="wordmark phone-only">LangLoop</Link>}
      side={
        <>
          <Link href="/home" className="wordmark">LangLoop</Link>
          <NavLink href="/home" label="Tổng quan" icon={House} />
          <NavLink href="/rewards" label="Thành tích" icon={Trophy} />
          <p className="nav-group">Ngôn ngữ của tôi</p>
          {enrollments.map((e) => (
            <Link key={e.lang} href={`/${e.lang}`} className="nav-link" data-center={e.lang} title={languages[e.lang].name}>
              <span className="nav-mascot"><Mascot lang={e.lang} size={28} /></span>
              <span className="nav-label">{languages[e.lang].name}</span><span className="nav-level">{e.level}</span>
            </Link>
          ))}
          {enrollments.length < 3 && <NavLink href="/languages/add" label="Thêm ngôn ngữ" icon={Plus} />}
          <hr />
          <NavLink href="/profile" label="Hồ sơ" icon={UserRound} />
          <NavLink href="/settings" label="Cài đặt" icon={Settings} />
        </>
      }
      bottom={
        <>
          <NavLink className="tab" href="/home" label="Tổng quan" icon={House} />
          <NavLink className="tab" href="/rewards" label="Thành tích" icon={Trophy} />
          <NavLink className="tab" href="/profile" label="Hồ sơ" icon={UserRound} />
        </>
      }
    >{children}</Shell>
  );
}

const href = (menu: CenterMenu, slug: string) => (slug ? `/${menu.lang}/${slug}` : `/${menu.lang}`);

/** Khung của một trung tâm ngôn ngữ. Menu do từng trung tâm khai báo. */
export function CenterShell({ menu, children }: { menu: CenterMenu; children: ReactNode }) {
  const info = languages[menu.lang];
  const link = (s: Pick<Section, "slug" | "label" | "icon">, className?: string) =>
    <NavLink key={s.slug} href={href(menu, s.slug)} label={s.label} icon={s.icon} lang={info.htmlLang} exact={s.slug === ""} className={className} />;
  return (
    <Shell
      center={menu.lang}
      top={<LanguageSwitcher current={menu.lang} />}
      side={
        <>
          <Link href="/home" className="back" title="Tổng quan"><ArrowLeft size={18} aria-hidden /><span className="nav-label">Tổng quan</span></Link>
          <p className="center-name"><span className="nav-mascot"><Mascot lang={menu.lang} size={48} /></span><span className="nav-label">{info.name}</span></p>
          {menu.sections.map((s, i) => {
            const before = menu.sections[i - 1];
            return (
              <div key={s.slug} className={s.group ? "in-group" : undefined}>
                {s.group && s.group !== before?.group && <p className="nav-group">{s.group}</p>}
                {!s.group && before?.group && <hr />}
                {link(s)}
              </div>
            );
          })}
        </>
      }
      bottom={
        <>
          {menu.tabs.map((s) => link(s, "tab"))}
          <MoreSheet menu={menu}>{menu.sections.filter((s) => !menu.tabs.some((t) => t.slug === s.slug)).map((s) => link(s))}</MoreSheet>
        </>
      }
    >{children}</Shell>
  );
}

/** Đổi trung tâm bằng cách chạm tên ngôn ngữ ở đầu trang. */
function LanguageSwitcher({ current }: { current: CenterMenu["lang"] }) {
  const { enrollments } = useSession();
  const ref = useRef<HTMLDetailsElement>(null);
  useEffect(() => {
    const close = (event: Event) => {
      const menu = ref.current;
      if (!menu?.open) return;
      if (event instanceof KeyboardEvent) {
        if (event.key !== "Escape") return;
        menu.querySelector("summary")?.focus();
      } else if (menu.contains(event.target as Node)) return;
      menu.open = false;
    };
    document.addEventListener("keydown", close);
    document.addEventListener("pointerdown", close);
    return () => { document.removeEventListener("keydown", close); document.removeEventListener("pointerdown", close); };
  }, []);
  return (
    <details className="switcher" ref={ref}>
      <summary aria-label={`${languages[current].name}. Đổi ngôn ngữ`}>
        <span className="nav-mascot phone-only"><Mascot lang={current} size={32} /></span>{languages[current].name}<ChevronDown size={18} aria-hidden />
      </summary>
      <ul>
        {enrollments.map((e) => (
          <li key={e.lang} data-center={e.lang}>
            <Link href={`/${e.lang}`} className="nav-link" aria-current={e.lang === current ? "true" : undefined} onClick={() => { if (ref.current) ref.current.open = false; }}>
              <span className="nav-mascot"><Mascot lang={e.lang} size={28} /></span>{languages[e.lang].name}<span className="nav-level">{e.level}</span>
            </Link>
          </li>
        ))}
        {enrollments.length < 3 && <li><Link href="/languages/add" className="nav-link"><Plus size={20} aria-hidden />Thêm ngôn ngữ</Link></li>}
      </ul>
    </details>
  );
}

/** Tấm trượt "Thêm" trên điện thoại: các mục còn lại và lối về Tổng quan. */
function MoreSheet({ menu, children }: { menu: CenterMenu; children: ReactNode }) {
  const ref = useRef<HTMLDialogElement>(null);
  const path = useMenuPath();
  const inside = !menu.tabs.some((t) => (t.slug ? path.startsWith(href(menu, t.slug)) : path === href(menu, "")));
  const close = () => ref.current?.close();
  return (
    <>
      <button type="button" className="tab" aria-haspopup="dialog" aria-current={inside ? "true" : undefined} onClick={() => ref.current?.showModal()}>
        <Ellipsis size={20} aria-hidden /><span className="nav-label">Thêm</span>
      </button>
      <dialog ref={ref} className="sheet" aria-label={`Mục khác của ${languages[menu.lang].name}`} onClick={(e) => { if (e.target === ref.current || (e.target as Element).closest("a")) close(); }}>
        <div>
          <p className="sheet-head"><b>{languages[menu.lang].name}</b><button type="button" className="icon-button" aria-label="Đóng" onClick={close}><X aria-hidden /></button></p>
          {children}
          <hr />
          <Link href="/home" className="nav-link"><ArrowLeft size={20} aria-hidden />Về Tổng quan</Link>
        </div>
      </dialog>
    </>
  );
}
