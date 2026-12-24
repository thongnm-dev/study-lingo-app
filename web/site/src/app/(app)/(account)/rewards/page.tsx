import type { Metadata } from "next";
import Link from "next/link";
import { Empty } from "../../../../ui/state";

export const metadata: Metadata = { title: "Thành tích" };

export default function Rewards() {
  return (
    <>
      <h1>Thành tích</h1>
      <Empty title="Phần này đang được xây" action={<Link href="/home" className="button secondary">Về Tổng quan</Link>}>
        XP, chuỗi ngày và nhiệm vụ sẽ hiện ở đây khi bạn học bài đầu tiên.
      </Empty>
    </>
  );
}
