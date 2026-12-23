import { cookies } from "next/headers";
import { redirect } from "next/navigation";

/** Trang gốc chỉ dẫn đường. Phiên có còn hiệu lực hay không do trang đích kiểm tra. */
export default async function Root() {
  redirect((await cookies()).has("langloop_session") ? "/home" : "/welcome");
}
