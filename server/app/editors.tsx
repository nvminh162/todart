import { useEffect, useRef, useState, type ReactNode, type FormEvent } from "react";
import { Check, Copy, LogOut, Plus, Star, Trash2, X } from "lucide-react";
import { colors, localDate, priorities, statuses, type Profile, type Task, type Draft, type Category } from "./model";

// Dialog gốc quản lý focus và Escape. Đang lưu thì giữ dialog mở để người dùng không gửi trùng.
export function Modal({ title, children, close, busy, error }: {
  title: string; children: ReactNode; close: () => void; busy: boolean; error: string;
}) {
  const ref = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    const dialog = ref.current!;
    dialog.showModal();
    dialog.querySelector<HTMLInputElement>("[data-focus]")?.focus();
    return () => dialog.close();
  }, []);
  return <dialog ref={ref} aria-labelledby="dialog-heading" onCancel={(event) => {
    event.preventDefault();
    if (!busy) close();
  }}>
    <div className="modal-heading"><h2 id="dialog-heading">{title}</h2>
      <button className="icon" title="Đóng" disabled={busy} onClick={close}><X /></button>
    </div>
    <fieldset disabled={busy}>{children}</fieldset>
    {error && <p role="alert">{error}</p>}
  </dialog>;
}

type Remove = { remove?: () => void; warning: string };

function Actions({ label, remove, warning, children }: Remove & { label: string; children?: ReactNode }) {
  const [confirm, setConfirm] = useState(false);
  if (confirm) return <div className="confirm">
    <p>{warning}</p>
    <div className="actions">
      <button type="button" className="button" onClick={() => setConfirm(false)}>Hủy</button>
      <button type="button" className="danger" onClick={remove}>Xác nhận xóa</button>
    </div>
  </div>;
  return <div className="actions">
    {remove && <button type="button" title="Xóa" className="icon remove" onClick={() => setConfirm(true)}><Trash2 /></button>}
    {children}
    <button type="submit" className="primary"><Check />{label}</button>
  </div>;
}

type TaskProps = {
  draft: Draft;
  categories: Category[];
  save: (draft: Draft) => void;
  remove?: () => void;
  duplicate?: () => void;
};

// Chỉnh trên bản nháp. Chỉ gửi các trường API cho phép, bỏ id, userId và các mốc do server quản lý.
export function TaskEditor({ draft, categories, save, remove, duplicate }: TaskProps) {
  const [starred, setStarred] = useState(draft.starred);
  const [steps, setSteps] = useState(draft.steps);
  const [pending, setPending] = useState("");
  const [due, setDue] = useState(draft.dueDate ? localDate(draft.dueDate) : "");
  const [date, time] = due.split("T");

  function addStep() {
    if (!pending.trim() || steps.length >= 30) return;
    setSteps([...steps, { title: pending.trim(), done: false }]);
    setPending("");
  }

  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const values = Object.fromEntries(new FormData(event.currentTarget));
    const list = pending.trim() ? [...steps, { title: pending.trim(), done: false }] : steps;
    save({
      title: String(values.title).trim(), description: String(values.description).trim() || null,
      categoryId: String(values.categoryId) || null, status: values.status as Task["status"],
      priority: values.priority as Task["priority"], starred,
      dueDate: date ? new Date(date + "T" + (time || "23:59")).toISOString() : null,
      steps: list.map((step) => ({ ...step, title: step.title.trim() })),
    });
  }

  return <form className="stack" onSubmit={submit}>
    <label>Tên công việc
      <span className="password">
        <input data-focus name="title" required pattern=".*\S.*" maxLength={160} placeholder="Bạn cần làm gì?" defaultValue={draft.title} />
        <button className={"icon star " + (starred ? "marked" : "")} type="button" aria-pressed={starred} title="Đánh dấu sao" onClick={() => setStarred(!starred)}><Star /></button>
      </span>
    </label>
    <label>Ghi chú<textarea name="description" maxLength={4000} rows={2} defaultValue={draft.description ?? ""} placeholder="Thêm mô tả..." /></label>
    <div className="fields">
      <label>Danh mục<select name="categoryId" defaultValue={draft.categoryId ?? ""}>
        <option value="">Không có</option>
        {categories.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
      </select></label>
      <label>Ưu tiên<select name="priority" defaultValue={draft.priority}>
        {Object.entries(priorities).map(([key, text]) => <option key={key} value={key}>{text}</option>)}
      </select></label>
      <label>Ngày hết hạn<input type="date" value={date} max="9999-12-31" onChange={(e) => setDue(e.target.value ? e.target.value + "T" + (time || "23:59") : "")} /></label>
      <label>Giờ<input type="time" value={time || ""} disabled={!date} onChange={(e) => setDue(date + "T" + e.target.value)} /></label>
    </div>
    <label>Trạng thái<select name="status" defaultValue={draft.status}>
      {Object.entries(statuses).map(([key, text]) => <option key={key} value={key}>{text}</option>)}
    </select></label>
    <div className="steps">
      <strong>Các bước nhỏ · {steps.filter((s) => s.done).length}/{steps.length}</strong>
      {steps.map((step, index) => <div key={index}>
        <input type="checkbox" aria-label={"Hoàn thành bước " + (index + 1)} checked={step.done}
          onChange={() => setSteps(steps.map((s, i) => i === index ? { ...s, done: !s.done } : s))} />
        <input aria-label={"Bước " + (index + 1)} maxLength={160} required pattern=".*\S.*" value={step.title}
          onChange={(e) => setSteps(steps.map((s, i) => i === index ? { ...s, title: e.target.value } : s))} />
        <button type="button" className="icon" title="Xóa bước" onClick={() => setSteps(steps.filter((_, i) => i !== index))}><X /></button>
      </div>)}
      {steps.length < 30 && <div>
        <input placeholder="Thêm bước nhỏ..." maxLength={160} value={pending} onChange={(e) => setPending(e.target.value)}
          onKeyDown={(event) => { if (event.key === "Enter") { event.preventDefault(); addStep(); } }} />
        <button type="button" className="icon" title="Thêm bước" onClick={addStep}><Plus /></button>
      </div>}
    </div>
    <Actions remove={remove} warning="Xóa vĩnh viễn công việc và các bước nhỏ?" label={remove ? "Lưu thay đổi" : "Thêm công việc"}>
      {duplicate && <button type="button" className="icon" title="Nhân bản công việc" onClick={duplicate}><Copy /></button>}
    </Actions>
  </form>;
}

export function CategoryEditor({ category, save, remove }: {
  category?: Category; save: (value: Omit<Category, "id">) => void; remove?: () => void;
}) {
  const [color, setColor] = useState(category?.color ?? colors[0]);
  return <form className="stack" onSubmit={(event) => {
    event.preventDefault();
    save({ name: String(new FormData(event.currentTarget).get("name")).trim(), color });
  }}>
    <label>Tên danh mục<input name="name" required pattern=".*\S.*" data-focus maxLength={60} defaultValue={category?.name} placeholder="Ví dụ: Công việc" /></label>
    <div className="swatches">{colors.map((value) => <button key={value} type="button" aria-label={"Màu " + value}
      style={{ background: value }} onClick={() => setColor(value)}>{value === color && <Check />}</button>)}
      <input aria-label="Màu tùy chọn" type="color" value={color} onChange={(e) => setColor(e.target.value)} />
    </div>
    <Actions remove={remove} warning="Xóa danh mục này? Công việc bên trong vẫn được giữ lại." label={category ? "Lưu thay đổi" : "Tạo danh mục"} />
  </form>;
}

export function ProfileEditor({ user, save, logout }: {
  user: Profile; save: (data: { name: string; bio: string | null }) => void; logout: () => void;
}) {
  return <form className="stack" onSubmit={(event) => {
    event.preventDefault();
    const values = new FormData(event.currentTarget);
    save({ name: String(values.get("name")).trim(), bio: String(values.get("bio")).trim() || null });
  }}>
    <p>{user.email}</p>
    <label>Tên hiển thị<input data-focus name="name" required pattern=".*\S.*" maxLength={80} defaultValue={user.name} /></label>
    <label>Giới thiệu<textarea name="bio" maxLength={300} defaultValue={user.bio ?? ""} /></label>
    <div className="actions">
      <button type="button" className="link remove" onClick={logout}><LogOut />Đăng xuất</button>
      <button className="primary">Lưu hồ sơ</button>
    </div>
  </form>;
}
