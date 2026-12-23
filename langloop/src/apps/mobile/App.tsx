import { brand, neutral, radius, space } from "@langloop/design-tokens";
import { StatusBar } from "expo-status-bar";
import { StyleSheet, Text, useColorScheme, View } from "react-native";

const centers = [["en", "Tiếng Anh"], ["ja", "Tiếng Nhật"], ["zh", "Tiếng Trung"]] as const;

/** Màn trống của Giai đoạn 0: chỉ để kiểm tra khung dự án và token màu. */
export default function App() {
  const theme = useColorScheme() === "dark" ? "dark" : "light";
  const n = neutral[theme];
  return (
    <View style={[styles.screen, { backgroundColor: n.bg }]}>
      <Text accessibilityRole="header" style={[styles.title, { color: n.text }]}>LangLoop</Text>
      {centers.map(([id, name]) => (
        <View key={id} style={[styles.card, { backgroundColor: brand[theme][id].primary }]}>
          <Text style={[styles.name, { color: brand[theme][id].onPrimary }]}>{name}</Text>
        </View>
      ))}
      <StatusBar style="auto" />
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, justifyContent: "center", padding: space[4], gap: space[4] },
  title: { fontSize: 24, fontWeight: "800" },
  card: { borderRadius: radius.card, padding: space[5] },
  name: { fontSize: 16, fontWeight: "700" },
});
