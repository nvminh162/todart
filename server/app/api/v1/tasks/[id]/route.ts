import { changeTask } from "@/lib/tasks";

export { getTask as GET, removeTask as DELETE } from "@/lib/tasks";
export const PATCH = changeTask();
