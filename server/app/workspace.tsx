import { useCallback, useEffect, useRef, useState, type ReactNode } from "react";
import {
  ArrowDownWideNarrow, CalendarDays, CalendarRange, ChartNoAxesColumn, CheckCheck, ChevronDown,
  ChevronsUpDown, CircleAlert, CircleCheckBig, ClipboardList, Columns3, Ellipsis, Folder,
  List, ListFilter, Menu, Plus, RefreshCw, Search, Star, X,
} from "lucide-react";
import { allTasks, api, atEndOfDay, blankTask, day, offsetDay, overdue, priorities, SessionExpired,
  statuses, type Category, type Draft, type Profile, type Status, type Task } from "./model";
import { Brand, Scene } from "./scene";
import { CategoryEditor, Modal, ProfileEditor, TaskEditor } from "./editors";
import { Insights, Tasks } from "./views";

type Editor = { type: "task"; draft: Draft; id?: string } | { type: "category"; category?: Category } | { type: "profile" };
type Props = { user: Profile; onProfile: (user: Profile) => void; signOut: (expired: boolean) => void; theme: ReactNode };
const pages = [
  { id: "all", label: "Tất cả công việc", icon: ClipboardList },
  { id: "today", label: "Hôm nay", icon: CalendarDays },
  { id: "week", label: "7 ngày tới", icon: CalendarRange },
  { id: "starred", label: "Đã đánh dấu", icon: Star },
  { id: "late", label: "Quá hạn", icon: CircleAlert },
  { id: "done", label: "Đã hoàn thành", icon: CircleCheckBig },
  { id: "stats", label: "Thống kê", icon: ChartNoAxesColumn },
];
const sortOptions = { newest: "Mới nhất", due: "Hạn gần nhất", priority: "Ưu tiên cao", title: "Tên A – Z" };
const rank = { high: 0, medium: 1, low: 2 };

export default function Workspace({ user, onProfile, signOut, theme }: Props) {
  const [tasks, setTasks] = useState<Task[]>([]);
  const [categories, setCategories] = useState<Category[]>([]);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [failure, setFailure] = useState("");
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");
  const [page, setPage] = useState("all");
  const [selectedDay, setSelectedDay] = useState("");
  const [board, setBoard] = useState(false);
  const [drawer, setDrawer] = useState(false);
  const [editor, setEditor] = useState<Editor | null>(null);
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState("");
  const [priority, setPriority] = useState("");
  const [sort, setSort] = useState("newest");
  const [now, setNow] = useState(() => new Date());
  const searchRef = useRef<HTMLInputElement>(null);
  const pending = useRef<AbortController | null>(null);
  const reading = page === "stats";
  const category = categories.find((item) => item.id === page);
  const week = Array.from({ length: 7 }, (_, index) => offsetDay(now, index));
  const activeDay = week.find((date) => day(date) === selectedDay);

  // Hủy request cũ khi tải lại hoặc rời workspace, tránh dữ liệu về muộn ghi đè lần mới.
  const load = useCallback(async () => {
    pending.current?.abort();
    const controller = new AbortController();
    pending.current = controller;
    const signal = controller.signal;
    setLoading(true);
    try {
      const [list, groups] = await Promise.all([
        allTasks(signal), api<Category[]>("/categories", "GET", undefined, signal),
      ]);
      if (signal.aborted) return;
      setTasks(list);
      setCategories(groups.data);
      setFailure("");
    } catch (e) {
      if (signal.aborted) return;
      if (e instanceof SessionExpired) signOut(true);
      else setFailure("Chưa tải được công việc. Kiểm tra kết nối và thử lại.");
    } finally {
      if (!signal.aborted) setLoading(false);
    }
  }, [signOut]);

  useEffect(() => {
    const init = window.setTimeout(() => {
      setBoard(localStorage.getItem("todart-layout") === "board");
      void load();
    }, 0);
    const clock = window.setInterval(() => setNow(new Date()), 30000);
    return () => { clearTimeout(init); clearInterval(clock); pending.current?.abort(); };
  }, [load]);

  useEffect(() => {
    if (!notice) return;
    const timer = window.setTimeout(() => setNotice(""), 3200);
    return () => clearTimeout(timer);
  }, [notice]);

  useEffect(() => {
    function shortcuts(event: KeyboardEvent) {
      if (editor) return;
      if (event.key === "Escape") setDrawer(false);
      if (event.target instanceof HTMLElement && event.target.matches("input, select, textarea")) return;
      if (event.key === "/" || ((event.metaKey || event.ctrlKey) && event.key === "k")) {
        event.preventDefault();
        searchRef.current?.focus();
      }
    }
    window.addEventListener("keydown", shortcuts);
    return () => window.removeEventListener("keydown", shortcuts);
  }, [editor]);

  // Chỉ đóng form sau khi server đã ghi thành công. Khi lỗi, giữ lại bản nháp.
  async function mutate(write: () => Promise<void>, text = "") {
    if (busy || loading) return;
    setBusy(true);
    setNotice("");
    setError("");
    try {
      await write();
      setEditor(null);
      setNotice(text);
      setNow(new Date());
    } catch (e) {
      if (e instanceof SessionExpired) signOut(true);
      else setError(e instanceof Error ? e.message : "Không thể lưu thay đổi.");
    } finally {
      setBusy(false);
    }
  }

  function navigate(next: string) {
    setPage(next);
    setSelectedDay("");
    setStatus("");
    setPriority("");
    setSearch("");
    setSort(["today", "week", "late"].includes(next) ? "due" : "newest");
    setDrawer(false);
    setError("");
  }

  function open(value: Editor) {
    if (busy || loading) return;
    setEditor(value);
    setDrawer(false);
    setError("");
  }

  function create(initial?: Status) {
    const dueDate = page === "today" ? atEndOfDay(now) : page === "week" ? atEndOfDay(activeDay ?? week[1]) : null;
    open({ type: "task", draft: { ...blankTask, categoryId: category?.id ?? null,
      priority: (priority || "medium") as Draft["priority"], starred: page === "starred", dueDate,
      status: initial ?? (status || "todo") as Status } });
  }

  function saveTask(changes: Partial<Draft>, id?: string) {
    return mutate(async () => {
      const { data } = await api<Task>(id ? "/tasks/" + id : "/tasks", id ? "PATCH" : "POST", changes);
      setTasks((old) => id ? old.map((task) => task.id === id ? data : task) : [data, ...old]);
      if (!id) {
        if (!belongs(data, page) || reading) navigate("all");
        if (activeDay && (!data.dueDate || day(data.dueDate) !== selectedDay)) setSelectedDay("");
        setSearch("");
        setStatus("");
        setPriority("");
      }
    }, !id ? "Đã thêm công việc" : editor ? "Đã lưu thay đổi" : changes.status === "done" ? "Đã hoàn thành công việc" : "");
  }

  function deleteTask(id: string) {
    return mutate(async () => {
      await api("/tasks/" + id, "DELETE");
      setTasks((old) => old.filter((t) => t.id !== id));
    }, "Đã xóa công việc");
  }

  function saveCategory(input: Omit<Category, "id">, id?: string) {
    return mutate(async () => {
      const { data } = await api<Category>(id ? "/categories/" + id : "/categories", id ? "PATCH" : "POST", input);
      setCategories((old) => [...old.filter((item) => item.id !== id), data].sort((a, b) => a.name.localeCompare(b.name, "vi")));
    }, "Đã lưu danh mục");
  }

  function deleteCategory(id: string) {
    return mutate(async () => {
      await api("/categories/" + id, "DELETE");
      setCategories((old) => old.filter((c) => c.id !== id));
      setTasks((old) => old.map((task) => task.categoryId === id ? { ...task, categoryId: null } : task));
      if (page === id) navigate("all");
    }, "Đã xóa danh mục và giữ lại công việc");
  }

  // Các chế độ xem dùng chung một tập dữ liệu để số đếm và danh sách luôn khớp.
  function belongs(task: Task, id: string) {
    const date = task.dueDate ? day(task.dueDate) : "";
    switch (id) {
      case "all": case "stats": return true;
      case "today": return date === day(now);
      case "week": return date >= day(now) && date < day(offsetDay(now, 7));
      case "starred": return task.starred;
      case "late": return overdue(task, now);
      case "done": return task.status === "done";
      default: return task.categoryId === id;
    }
  }

  const group = tasks.filter((t) => belongs(t, page));
  const completed = group.filter((t) => t.status === "done").length;
  const percent = group.length ? Math.round(100 * completed / group.length) : 0;
  const keyword = search.trim().toLocaleLowerCase("vi");
  const matched = group.filter((task) => (!activeDay || (task.dueDate && day(task.dueDate) === selectedDay)) &&
    (!priority || task.priority === priority) &&
    [task.title, task.description, ...task.steps.map((s) => s.title)].some((text) => text?.toLocaleLowerCase("vi").includes(keyword)));
  const result = matched.filter((t) => !status || status === t.status);
  if (sort === "due") result.sort((a, b) => (a.dueDate ?? "z").localeCompare(b.dueDate ?? "z"));
  if (sort === "priority") result.sort((a, b) => rank[a.priority] - rank[b.priority]);
  if (sort === "title") result.sort((a, b) => a.title.localeCompare(b.title, "vi"));
  const isFiltered = !!(priority || keyword || status);
  const pageTitle = category?.name ?? pages.find((item) => item.id === page)?.label ?? "Danh mục";
  const tabOptions = { "": "Tất cả", ...statuses };
  function layout(next: boolean) {
    setBoard(next);
    setStatus("");
    localStorage.setItem("todart-layout", next ? "board" : "list");
  }
  return <div className="workspace">
    {drawer && <button className="scrim" aria-label="Đóng menu" onClick={() => setDrawer(false)} />}
    <aside className={drawer ? "sidebar open" : "sidebar"}>
      <header><Brand /><button className="icon mobile" title="Đóng menu" onClick={() => setDrawer(false)}><X /></button></header>
      <nav>
        <h3>Không gian của tôi</h3>
        {pages.map(({ id, label, icon: Icon }) => <button key={id} className={page === id ? "active" : ""} onClick={() => navigate(id)}>
          <Icon />{label}{id !== "stats" && <small>{tasks.filter((task) => belongs(task, id)).length}</small>}
        </button>)}
        <div className="category-title"><h3>Danh mục</h3>
          <button className="icon" title="Thêm danh mục" onClick={() => open({ type: "category" })}><Plus /></button>
        </div>
        {categories.map((c) => <div key={c.id} className={"category " + (page === c.id ? "active" : "")}>
          <button onClick={() => navigate(c.id)}><i style={{ background: c.color }} /><span>{c.name}</span></button>
          <button className="icon" title={"Sửa danh mục " + c.name} onClick={() => open({ type: "category", category: c })}><Ellipsis /></button>
        </div>)}
        {!categories.length && <button className="new-group" onClick={() => open({ type: "category" })}><Folder />Tạo danh mục</button>}
      </nav>
      <button className="account" onClick={() => open({ type: "profile" })}>
        <b>{user.name[0]?.toUpperCase()}</b>
        <span><strong>{user.name}</strong><small>{user.email}</small></span><ChevronsUpDown />
      </button>
    </aside>
    <main className="content">
      <header className="topbar">
        <button className="icon mobile" aria-label="Mở menu" onClick={() => setDrawer(true)}><Menu /></button>
        <div className="search"><Search /><input type="search" placeholder="Tìm công việc..." ref={searchRef} maxLength={100}
          aria-label="Tìm công việc" value={search} onChange={(e) => { if (reading) navigate("all"); setSearch(e.target.value); }} />
          {!search && <kbd>/</kbd>}
        </div>
        <button className="icon reload" title="Tải lại" disabled={busy || loading} onClick={() => void load()}><RefreshCw /></button>
        {theme}
        <button className="primary add" aria-label="Thêm công việc" disabled={busy || loading || !!failure} onClick={() => create()}><Plus /><span>Thêm công việc</span></button>
      </header>
      <div className="banner">
        <Scene />
        <div className="banner-copy">
          <p>{now.toLocaleDateString("vi-VN", { weekday: "long", day: "numeric", month: "long", year: "numeric" })}</p>
          <h1>{pageTitle}</h1>
          <div className="progress"><strong>{percent}%</strong><div className="track"><div style={{ width: percent + "%" }} /></div>
            <span>{completed}/{group.length} hoàn thành</span></div>
        </div>
      </div>
      {error && !editor && <p role="alert">{error}</p>}
      {failure ? <div className="empty"><p>{failure}</p><button className="button" onClick={load}>Thử lại</button></div>
        : loading ? <div className="empty" role="status">Đang tải công việc…</div>
        : reading ? <Insights tasks={tasks} categories={categories} now={now} />
        : <>
          {page === "week" && <div className="week" aria-label="Chọn ngày">
            {week.map((date) => {
              const key = day(date);
              const count = group.filter((task) => task.dueDate && day(task.dueDate) === key).length;
              return <button key={key} aria-pressed={selectedDay === key} title={date.toLocaleDateString("vi-VN")}
                onClick={() => setSelectedDay(selectedDay === key ? "" : key)}>
                <small>{["CN", "T2", "T3", "T4", "T5", "T6", "T7"][date.getDay()]}</small>
                <strong>{date.getDate()}</strong><small>{count} việc</small>
              </button>;
            })}
          </div>}
          <div className="toolbar">
            <div className="segments">
              <button className={!board ? "selected" : ""} onClick={() => layout(false)}><List />Danh sách</button>
              <button className={board ? "selected" : ""} onClick={() => layout(true)}><Columns3 />Bảng</button>
            </div>
            <div className={"pick " + (priority ? "chosen" : "")}>
              <ListFilter /><span>{priorities[priority as Task["priority"]] || "Ưu tiên"}</span><ChevronDown />
              <select aria-label="Lọc ưu tiên" value={priority} onChange={(e) => setPriority(e.target.value)}>
                <option value="">Mọi ưu tiên</option>
                {Object.entries(priorities).map(([key, title]) => <option value={key} key={key}>{title}</option>)}
              </select>
            </div>
            <div className="pick">
              <ArrowDownWideNarrow /><span>{sortOptions[sort as keyof typeof sortOptions]}</span><ChevronDown />
              <select aria-label="Sắp xếp" value={sort} onChange={(e) => setSort(e.target.value)}>
                {Object.entries(sortOptions).map(([key, title]) => <option value={key} key={key}>{title}</option>)}
              </select>
            </div>
          </div>
          {!board && page !== "done" && <div className="tabs">{Object.entries(tabOptions).map(([key, label]) =>
            <button key={key} className={status === key ? "selected" : ""} onClick={() => setStatus(key)}>
              {label}<small>{key ? matched.filter((t) => t.status === key).length : matched.length}</small>
            </button>)}</div>}
          {result.length || (board && !isFiltered) ? <Tasks tasks={result} categories={categories} now={now} busy={busy}
            board={board} create={create} edit={(task) => open({ type: "task", id: task.id, draft: task })}
            change={(task, changes) => void saveTask(changes, task.id)} /> :
            <div className="empty">
              <div className="empty-symbol">{isFiltered ? <Search /> : <CheckCheck />}</div>
              <h2>{isFiltered ? "Không tìm thấy công việc" : page === "late" ? "Không có việc quá hạn" : "Danh sách đang trống"}</h2>
              {isFiltered ? <button className="link" onClick={() => navigate(page)}>Xóa bộ lọc</button>
                : <button className="link" onClick={() => create()}><Plus />Thêm công việc</button>}
            </div>}
        </>}
    </main>
    {notice && <div role="status" className="toast"><CircleCheckBig />{notice}</div>}
    {editor && <Modal busy={busy} error={error} close={() => { setEditor(null); setError(""); }} title={
      editor.type === "profile" ? "Hồ sơ của bạn" : editor.type === "category" ? editor.category ? "Sửa danh mục" : "Thêm danh mục" :
      editor.id ? "Chi tiết công việc" : "Thêm công việc"}>
      {editor.type === "task" && <TaskEditor key={editor.id ?? "new"} draft={editor.draft} categories={categories}
        save={(data) => void saveTask(data, editor.id)}
        remove={editor.id ? () => void deleteTask(editor.id!) : undefined}
        duplicate={editor.id ? () => open({ type: "task", draft: { ...editor.draft,
          title: (editor.draft.title + " (bản sao)").slice(0, 160), status: "todo",
          steps: editor.draft.steps.map((s) => ({ ...s, done: false })) } }) : undefined} />}
      {editor.type === "category" && <CategoryEditor category={editor.category} save={(data) => void saveCategory(data, editor.category?.id)}
        remove={editor.category ? () => void deleteCategory(editor.category!.id) : undefined} />}
      {editor.type === "profile" && <ProfileEditor user={user} logout={() => void mutate(async () => {
        await api("/auth/logout", "POST");
        signOut(false);
      })} save={(data) => void mutate(async () => {
        onProfile((await api<Profile>("/users/me", "PATCH", data)).data);
      }, "Đã lưu hồ sơ")} />}
    </Modal>}
  </div>;
}
