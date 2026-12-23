"use client";
import { CenterHome } from "../../../centers/center";
import { EnglishHome } from "../../../centers/en/home";
import { menu } from "../../../centers/en/menu";

export default function Page() {
  return <CenterHome menu={menu} roadmap="Lộ trình CEFR"><EnglishHome /></CenterHome>;
}
