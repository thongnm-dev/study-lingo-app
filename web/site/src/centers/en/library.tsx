"use client";
import { Entry, Library } from "../../study/library";
import { PracticePage } from "../../study/practice";
import { ReviewPage } from "../../study/review";
import { Listen } from "../../study/sound";
import { english } from "../../study/text";
import { Point, Word } from "./items";
import { lessonHref, type EnglishDue, type EnglishPoint, type EnglishWord } from "./study";

const lesson = ({ lesson: l }: EnglishWord | EnglishPoint) => ({ href: lessonHref(l.id), title: l.titleVi });
const chapter = ({ lesson }: EnglishWord | EnglishPoint) => ({ id: lesson.chapterTitleVi, title: lesson.chapterTitleVi });

/** EN-07. Từ vựng theo bài. */
export const Vocabulary = () => (
  <Library<EnglishWord> lang="en" kind="vocabulary" reading="Phiên âm" group={({ lesson }) => ({ id: lesson.id, title: lesson.titleVi })}
    row={(v) => ({ text: <span lang="en">{v.headword}</span>, reading: v.ipaUs, vi: v.vi })} />
);

/** EN-08. */
export const WordPage = () => <Entry<EnglishWord> lang="en" kind="vocabulary" name={(v) => v.headword} view={(v) => <Word v={v} />} lesson={lesson} />;

/** EN-05. Ngữ pháp theo chương. */
export const Grammar = () => <Library<EnglishPoint> lang="en" kind="grammar" group={chapter} row={(g) => ({ text: g.titleVi, vi: g.usageVi })} />;

/** EN-06. */
export const PointPage = () => <Entry<EnglishPoint> lang="en" kind="grammar" name={(g) => g.titleVi} view={(g) => <Point g={g} />} lesson={lesson} />;

export const Practice = () => <PracticePage lang="en" render={english} />;

/** EN-09. */
export const Review = () => (
  <ReviewPage<EnglishDue> lang="en" faces={({ vocab: v, grammar: g }) => (v
    ? { front: <><h1 lang="en">{v.headword}</h1><Listen src={v.audio} auto label="Nghe từ này" /></>, ask: "Nghĩa là gì?", back: <Word v={v} /> }
    : { front: <h1>{g!.titleVi}</h1>, ask: "Công thức và cách dùng thế nào?", back: <Point g={g!} /> })} />
);
