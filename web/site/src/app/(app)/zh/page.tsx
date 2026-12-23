"use client";
import { CenterHome } from "../../../centers/center";
import { ChineseHome } from "../../../centers/zh/home";
import { menu } from "../../../centers/zh/menu";

export default function Page() {
  return <CenterHome menu={menu} roadmap="Lộ trình HSK"><ChineseHome /></CenterHome>;
}
