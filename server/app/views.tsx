import { useState } from "react";
import {
  CalendarDays, Check, CircleDashed, Flag, ListChecks, MoreHorizontal, Plus, Star, StickyNote,
} from "lucide-react";
import {
  day, dueLabel, offsetDay, overdue, priorities, statuses,
  type Category, type Task, type Status, type Draft,
} from "./model";

type ViewProps = {
  tasks: Task[];
  categories: Category[];
  now: Date;
  board: boolean;
  busy: boolean;
  edit: (task: Task) => void;
  create: (status: Status) => void;
  change: (task: Task, changes: Partial<Draft>) => void;
};

// Dùng chung thao tác trên hàng và thẻ. Select cho phép đổi cột trên màn hình cảm ứng.
function TaskItem({ task, view }: { task: Task; view: ViewProps }) {
  const { change, categories, board, edit, now, busy } = view;
  const category = categories.find((item) => item.id === task.categoryId);
  const done = task.status === "done";
  const late = overdue(task, now);
  const due = task.dueDate;
  return <article className={"task " + (done ? "done" : "")} draggable={board && !busy}
    onDragStart={(event) => event.dataTransfer.setData("text/plain", task.id)}>
    <button disabled={busy} className="complete" aria-label={(done ? "Mở lại " : "Hoàn thành ") + task.title}
      aria-pressed={done} onClick={() => change(task, { status: done ? "todo" : "done" })}>
      <span><Check /></span>
    </button>
    <button className="task-name" onClick={() => edit(task)} title={task.title}>
      <span>{task.title}</span>
      <small>
        {category && <span><i style={{ background: category.color }} />{category.name}</span>}
        {task.steps.length > 0 && <span><ListChecks />{task.steps.filter((s) => s.done).length}/{task.steps.length}</span>}
        {task.description && <StickyNote aria-label="Có ghi chú" />}
      </small>
    </button>
    <div className={"status " + task.status}>
      <span>{statuses[task.status]}</span>
      <select value={task.status} disabled={busy} aria-label={"Trạng thái " + task.title}
        onChange={(event) => change(task, { status: event.target.value as Status })}>
        {Object.entries(statuses).map(([key, text]) => <option key={key} value={key}>{text}</option>)}
      </select>
    </div>
    <span className={"priority " + task.priority}><Flag />{priorities[task.priority]}</span>
    <span title={due ? new Date(due).toLocaleString("vi-VN") : "Không có hạn"}
      className={"due " + (late ? "late" : due && day(due) === day(now) && !done ? "today" : "")}>
      {due ? <><CalendarDays />{dueLabel(due, now)}</> : "—"}
    </span>
    <button disabled={busy} className={"icon star " + (task.starred ? "marked" : "")} title={task.starred ? "Bỏ đánh dấu sao" : "Đánh dấu sao"}
      aria-pressed={task.starred} onClick={() => change(task, { starred: !task.starred })}><Star /></button>
    <button className="icon details" title="Chi tiết công việc" onClick={() => edit(task)}><MoreHorizontal /></button>
  </article>;
}

export function Tasks(view: ViewProps) {
  const [over, setOver] = useState("");
  if (!view.board) return <div className="list-view">{view.tasks.map((task) =>
    <TaskItem key={task.id} task={task} view={view} />)}</div>;
  return <div className="board">
    {(Object.keys(statuses) as Status[]).map((status) => {
      const items = view.tasks.filter((task) => task.status === status);
      return <section key={status} className={over === status ? "drag-over" : ""}
        onDragOver={(event) => { event.preventDefault(); setOver(status); }}
        onDragLeave={(event) => { if (!event.currentTarget.contains(event.relatedTarget as Node)) setOver(""); }}
        onDragEnd={() => setOver("")}
        onDrop={(event) => {
          event.preventDefault();
          setOver("");
          const task = view.tasks.find((t) => t.id === event.dataTransfer.getData("text/plain"));
          if (task && task.status !== status) view.change(task, { status });
        }}>
        <header><i className={status} />{statuses[status]} <small>{items.length}</small>
          <button className="icon" title={"Thêm vào " + statuses[status]} onClick={() => view.create(status)}><Plus /></button>
        </header>
        {items.map((task) => <TaskItem key={task.id} task={task} view={view} />)}
        {!items.length && <button className="drop" onClick={() => view.create(status)}><CircleDashed />Thêm công việc</button>}
      </section>;
    })}
  </div>;
}

// Đếm theo ngày địa phương của người xem. Dữ liệu cũ thiếu completedAt vẫn được tính vào tổng.
export function Insights({ tasks, categories, now }: Pick<ViewProps, "tasks" | "categories" | "now">) {
  const days = Array.from({ length: 7 }, (_, i) => offsetDay(now, i - 6));
  const counts = days.map((date) => tasks.filter((t) => t.completedAt && day(t.completedAt) === day(date)).length);
  const peak = Math.max(1, ...counts);
  const groups = [...categories, { id: null, name: "Chưa phân loại", color: "#94a3b8" }];
  return <div className="insights">
    <div className="totals">
      {Object.entries(statuses).map(([status, title]) => <div key={status}>
        <span><i className={status} />{title}</span><strong>{tasks.filter((task) => task.status === status).length}</strong>
      </div>)}
      <div><span><i className="late" />Quá hạn</span><strong>{tasks.filter((task) => overdue(task, now)).length}</strong></div>
    </div>
    <section><h2>Hoàn thành trong 7 ngày qua</h2>
      <div className="bars">{days.map((date, index) =>
        <div key={day(date)}><strong>{counts[index]}</strong><span style={{ height: 4 + 124 * counts[index] / peak }} />
          <small>{date.getDate()}/{date.getMonth() + 1}</small></div>)}
      </div>
    </section>
    <section><h2>Tiến độ theo danh mục</h2>
      {groups.map((c) => {
        const group = tasks.filter((task) => task.categoryId === c.id);
        const done = group.filter((task) => task.status === "done").length;
        return <div className="category-progress" key={c.name + c.id}>
          <span><i style={{ background: c.color }} />{c.name}</span><small>{done}/{group.length}</small>
          <div className="track"><div style={{ width: (100 * done / (group.length || 1)) + "%", background: c.color }} /></div>
        </div>;
      })}
    </section>
  </div>;
}
