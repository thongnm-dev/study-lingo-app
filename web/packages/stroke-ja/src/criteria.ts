export interface Criteria {
  /** Mức khớp tăng thêm khi đổi thứ tự, vượt ngưỡng này thì báo sai thứ tự. */
  reorderGain: number;
  /** Mức khớp tăng thêm khi đảo chiều nét, vượt ngưỡng này thì báo sai hướng. */
  reversedGain: number;
  /** Độ lệch hình dạng tối đa cho mức tốt và mức khá. */
  shapeGood: number;
  shapeFair: number;
  /** Chiều dài nét so với mẫu. */
  minLength: number;
  maxLength: number;
  /** Chữ dễ nhầm phải khớp hơn mức này thì mới báo. */
  rivalMargin: number;
  /** Lệch tâm nét, chỉ để khuyên. */
  offset: number;
}

const kana: Criteria = { reorderGain: 0.05, reversedGain: 0.04, shapeGood: 0.05, shapeFair: 0.1, minLength: 0.4, maxLength: 2.2, rivalMargin: 0.004, offset: 0.12 };
const kanji: Criteria = { reorderGain: 0.05, reversedGain: 0.04, shapeGood: 0.05, shapeFair: 0.1, minLength: 0.4, maxLength: 2.2, rivalMargin: 0.004, offset: 0.12 };

const isKana = (char: string) => /^[\u3040-\u30ff]/.test(char);
export const criteriaFor = (char: string): Criteria => (isKana(char) ? kana : kanji);
