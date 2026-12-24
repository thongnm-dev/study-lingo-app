"use client";
import { BookOpen, Headphones, Mic, PencilLine } from "lucide-react";
import { Study } from "../../study/load";
import { UnitRow } from "../../study/unit";
import { kinds, lessonHref, type EnglishRoadmap } from "./study";

export const skills = [
  { type: "listening", icon: Headphones, about: "Hội thoại ngắn theo tình huống" },
  { type: "speaking", icon: Mic, about: "Nghe mẫu rồi nói theo" },
  { type: "reading", icon: BookOpen, about: "Đoạn ngắn với từ đã học" },
  { type: "writing", icon: PencilLine, about: "Sắp xếp và dựng câu" },
] as const;

/** Bài của lộ trình xếp theo kỹ năng. Phần luyện riêng từng kỹ năng làm ở đợt sau. */
export function Skills() {
  return (
    <>
      <title>Kỹ năng | Tiếng Anh | LangLoop</title>
      <h1>Kỹ năng</h1>
      <Study<EnglishRoadmap> lang="en" path="/roadmap">
        {({ chapters }) => (
          <div className="columns">
            {skills.map(({ type, icon: Icon, about }) => {
              const lessons = chapters.flatMap((c) => c.lessons).filter((l) => l.type === type);
              return (
                <section key={type} id={type} className="card">
                  <h2 className="with-icon"><Icon aria-hidden />{kinds[type]}</h2>
                  <p className="muted">{about}</p>
                  {lessons.length > 0
                    ? <ul className="rows">{lessons.map((l) => <UnitRow key={l.id} unit={l} href={lessonHref(l.id)} kind={kinds[l.type]} />)}</ul>
                    : <p className="soon">Bài {kinds[type].toLowerCase()} đang được soạn.</p>}
                </section>
              );
            })}
          </div>
        )}
      </Study>
    </>
  );
}
