"use client";
import { useEffect, useState } from "react";
import { useSession } from "../account/session";
import { flush, pending } from "./store";

/** Gửi các kết quả còn chờ khi mở trang, khi có mạng lại và khi quay lại tab. */
export function PendingSync() {
  const { user } = useSession();
  const [count, setCount] = useState(0);
  useEffect(() => {
    const sync = () => {
      if (pending(user.id).length === 0) return setCount(0);
      void flush(user.id).then(() => setCount(pending(user.id).length));
    };
    const show = () => { if (document.visibilityState === "visible") sync(); };
    sync();
    window.addEventListener("online", sync);
    document.addEventListener("visibilitychange", show);
    return () => { window.removeEventListener("online", sync); document.removeEventListener("visibilitychange", show); };
  }, [user.id]);
  return count > 0 ? <p role="status" className="waiting">{count} kết quả học đang chờ gửi. LangLoop sẽ gửi khi có mạng.</p> : null;
}
