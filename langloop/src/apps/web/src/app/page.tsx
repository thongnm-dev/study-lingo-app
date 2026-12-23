const centers = [["en", "Tiếng Anh"], ["ja", "Tiếng Nhật"], ["zh", "Tiếng Trung"]] as const;

/** Trang trống của Giai đoạn 0: chỉ để kiểm tra khung dự án và token màu. */
export default function Home() {
  return (
    <main>
      <h1>LangLoop</h1>
      <ul className="centers">{centers.map(([id, name]) => <li key={id} data-center={id}>{name}</li>)}</ul>
    </main>
  );
}
