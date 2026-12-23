"use client";
import type { ReactNode } from "react";
import { Center } from "../../../centers/center";
import { menu } from "../../../centers/en/menu";

export default function Layout({ children }: { children: ReactNode }) {
  return <Center menu={menu}>{children}</Center>;
}
