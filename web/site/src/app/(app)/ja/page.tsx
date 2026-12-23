"use client";
import { CenterHome } from "../../../centers/center";
import { JapaneseHome } from "../../../centers/ja/home";
import { menu } from "../../../centers/ja/menu";

export default function Page() {
  return <CenterHome menu={menu} roadmap="Đường lên JLPT"><JapaneseHome /></CenterHome>;
}
