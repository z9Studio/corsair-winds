# The Shattered Compass Loop — thiết kế (Giai đoạn 1)

Ngày: 2026-12-12 · Trạng thái: đã chốt (người chơi giao quyền quyết định cho người thiết kế)

## 1. Ý định

Người chơi chán vì ba lý do mà nghiên cứu (`reports/Tinh hoa game hàng hải.md`) chỉ ra:
- thông tin miễn phí và luôn đúng, nên arbitrage được giải ngay;
- thời gian không có giá;
- chết chỉ là thua.

Giai đoạn 1 biến game thành một **vòng lặp thời gian kiểu Outer Wilds**. Mỗi vòng dài 2 năm trong game. Hết giờ hoặc chết thì La Bàn Vỡ kéo thuyền trưởng về tháng 1 năm 1665. Thế giới lặp lại y hệt, nhưng thuyền trưởng **nhớ** những gì đã thấy. Hiểu biết là tiến trình thật của game, không phải vàng.

## 2. Mục tiêu, ngoài phạm vi, điều phải tránh

**Mục tiêu**
1. Lịch sự kiện thế giới cố định theo seed: sự kiện thị trường và hạm đội bạc xảy ra đúng tuần, đúng cảng ở mọi vòng.
2. Thuyền trưởng ghi nhớ sự kiện đã chứng kiến hoặc đã nghe đồn, và vòng sau thấy trước chúng trong "Compass Visions".
3. Đồng hồ tận thế luôn hiển thị. Vòng mới bắt đầu khi chết hoặc khi hết giờ.
4. Có đích để phá vòng lặp: đạt mục tiêu tài sản trước hạn chót.

**Ngoài phạm vi giai đoạn 1**
- Chế độ Story. Vòng lặp chỉ có trong Free Trade.
- Đối thủ AI, tin giả, giá có tuổi.
- Tua nhanh đầu vòng, tiếp tục Story trong vòng lặp.
- Ảnh và âm thanh mới.

**Điều phải tránh**
- Làm hỏng chế độ Standard và Ironman hiện có.
- Làm hỏng save cũ.
- Để người chơi save-scum. Chế độ vòng lặp tự lưu như Ironman.

## 3. Các hướng đã cân nhắc

| Hướng | Lý do bỏ hoặc chọn |
|---|---|
| Tin theo cánh buồm (giấu giá, ghi tuổi) | Nghiên cứu cho thấy người chơi thấy bị phạt khi thông tin bị giấu (X4, Elite). |
| Chuyến đi có sự kiện lựa chọn kiểu FTL | Tốt nhưng tốn nhiều nội dung viết. Để giai đoạn sau, nó sẽ ghép vào vòng lặp. |
| **Vòng lặp La Bàn Vỡ** (đã chọn) | Thông tin được giành lấy chứ không bị giấu. Thời gian có giá. Chết thành tiến trình. Dùng lại seed deterministic sẵn có và tên chiến dịch. |

## 4. Thiết kế

### 4.1 Chế độ chơi

- Thêm `DifficultyRule.compassLoop`: tên hiển thị "Shattered Compass", mô tả "2-year time loop. Death or doom rewinds you to 1665 — the world repeats, your memory stays."
- Chỉ chọn được khi mode là Free Trade. Màn New Game xoay vòng Standard → Ironman → Shattered Compass. Khi chọn Story, nút này phải bỏ qua hoặc khoá Shattered Compass.
- Tự lưu như Ironman. Thêm `DifficultyRule.autosaves` (true cho ironman và compassLoop) và thay mọi chỗ `difficulty == .ironman` trong controller bằng property này.
- Dùng slot `SaveManager.ironmanSlotID` cho autosave.

### 4.2 Biên niên thế giới

- `ChronicleEvent` (Codable, Hashable): `id: String`, `week: Int`, `portID: String`, `kind: ChronicleKind`, `duration: Int`.
  - `ChronicleKind` là `.market(RegionalEventKind)` hoặc `.silverFleet`. Builder chọn cách encode.
  - `id` ghép từ tuần, cảng và loại, nên ổn định qua các vòng.
- `ChronicleEngine.schedule(seed:activePortIDs:pirateHeld:) -> [ChronicleEvent]` là hàm thuần.
  - Dùng `SeededRandom` riêng với seed `seed ^ 0xC0FFEE`, không dùng chung rng của trận.
  - Lịch phủ tuần 0 tới `loopWeeks` (96).
  - Sự kiện thị trường: mỗi cảng không phải cảng cướp biển, mỗi tuần, xác suất 8%, kéo dài 2–4 tuần, không chồng lên nhau trong cùng cảng. Giữ đúng phân bố hiện tại.
  - Hạm đội bạc: 3 sự kiện mỗi vòng, ở tuần ngẫu nhiên trong khoảng 10–90 và cách nhau ít nhất 12 tuần, tại cảng ngẫu nhiên không phải cảng cướp biển, mỗi lần kéo dài 2 tuần.
- Chỉ khi `difficulty == .compassLoop`, `EconomyEngine.tickWeeklyMarkets` lấy sự kiện thị trường từ lịch thay vì tung `rng.chance(0.08)`. Chế độ khác giữ nguyên hành vi.
- Lịch được tính lại từ `state.seed`, không lưu vào save. Có thể cache.

### 4.3 Hạm đội bạc

- Cập cảng X trong cửa sổ của một sự kiện `silverFleet` tại X mà chưa cướp ở vòng này thì gặp trận "Spanish Silver Fleet".
- Trận gồm 1 galleon chở bạc và 2 tàu hộ tống brig.
  - Galleon: hull `260 + tier × 30`, súng `16 + tier × 2`, bounty `45_000 + tier × 15_000`.
  - Hộ tống: theo công thức brig hiện có.
- Thắng trận thì nhận thêm 10–20 thùng `gems` nếu còn chỗ trong khoang (bỏ qua điều kiện mở khoá gems).
- Trận nổ ra ở `VoyageEngine.startVoyage`, cùng chỗ với trận nemesis, trước phục kích thường. Đánh dấu đã cướp vào `compass.lootedFleetIDs` của vòng hiện tại.

### 4.4 Sổ ký ức (CompassState)

`GameState.compass: CompassState?` chỉ có giá trị ở chế độ vòng lặp. Các field:
- `loop: Int`, bắt đầu từ 1;
- `knownEventIDs: Set<String>`, giữ qua các vòng;
- `lootedFleetIDs: Set<String>`, reset mỗi vòng;
- `bestNetWorth: Int`, giữ qua các vòng;
- `deaths: Int`, giữ qua các vòng.

Decode khoan dung: thiếu key thì là `nil`.

**Ghi nhớ một sự kiện khi:**
- cập cảng đang có sự kiện đó, hoặc cảng đó đang có hạm đội bạc;
- mua rượu ở quán, thì ghi nhớ thêm 1 sự kiện **trong tương lai** chưa biết (ưu tiên hạm đội bạc). Tin đồn tương ứng có dạng "An old salt swears a Spanish silver fleet will anchor at Havana around Wk 2, Mar 1666."

Đây là cách người chơi chủ động săn ký ức.

### 4.5 Đồng hồ và tua lại

- `loopWeeks = 96`. Mốc tận thế: "Port Royale falls" ở tuần 96. Lý do trong truyện: kho thuốc súng của Syndicate dưới cảng.
- **Tua lại** khi `totalWeeks >= 96`, hoặc khi chết (bị đánh chìm, hoặc phá sản thành game over):
  - `GameEngine.newGame` với cùng seed, captain, mode, difficulty và tên;
  - chép sang `compass` đã cập nhật: `loop + 1`, `deaths + 1` nếu chết, `bestNetWorth = max(...)`, `lootedFleetIDs` rỗng;
  - controller đặt lại `rng = SeededRandom(seed: seed &+ 17)` để vòng mới deterministic như vòng đầu.
- **Phá vòng lặp:** net worth ≥ 750_000 trước tuần 96 thì `isVictory = true`. Màn chiến thắng nói "The compass mends. You broke the loop in N lives."
- Logic tua lại nằm ở Core (`CompassEngine.rewind(state:died:) -> GameState`), có test.

### 4.6 Giao diện

- **Đồng hồ:** dòng chữ "⏳ Port Royale falls in N weeks · Loop L" ở chỗ hợp lý trong thanh bên hoặc thanh log đáy. Chuyển đỏ khi còn ≤ 12 tuần.
- **Compass Visions:** một mục trong drawer `CAPTAIN'S LOG` liệt kê các sự kiện đã biết, sắp theo tuần, đánh dấu sự kiện đã qua và sự kiện sắp tới (tối đa 12 dòng tới). Ví dụ: "Wk 3, Apr 1665 · Havana · Festival — sugar, cocoa, wine +22%".
- **Hải đồ:** cảng có sự kiện đã biết trong 8 tuần tới hiện một ký hiệu nhỏ. Builder chọn cách vẽ trong `WorldMapMarkers` nếu còn chỗ dưới giới hạn dòng. Phần này không bắt buộc.
- **Màn tua lại:** thay overlay game over bằng "The Compass Shatters". Hiện lý do (chết hay hết giờ), số vòng, số ký ức đã có và net worth tốt nhất, kèm nút "Return to January 1665".
- Mọi chữ trong game bằng tiếng Anh.

## 5. Ràng buộc

- Mỗi file trong Sources, Tests, scripts tối đa 250 dòng; không ký tự tiếng Việt trong file Swift (`scripts/verify_limits.sh`).
- Swift 6, không thêm dependency. Core không import Media hoặc App.
- Save cũ load được: field mới decode khoan dung.
- Repo có phiên khác đang commit song song. Chỉ sửa những file cần cho tính năng này.

## 6. Kiểm chứng

Test mới:
1. `schedule` deterministic: cùng seed cho cùng lịch, khác seed cho lịch khác. Đúng 3 hạm đội bạc cách nhau ít nhất 12 tuần, không chồng sự kiện trong một cảng.
2. Ở chế độ compassLoop, sự kiện thị trường của cảng khớp lịch sau N tuần, dù người chơi làm gì.
3. Cập cảng đang có sự kiện thì ghi nhớ sự kiện đó. Mua rượu thì ghi nhớ một sự kiện tương lai.
4. Tua lại khi chết hoặc khi tới tuần 96: ký ức giữ lại, vàng và tàu reset, `loop` tăng, `lootedFleetIDs` rỗng.
5. Cập cảng trong cửa sổ hạm đội bạc thì gặp trận. Thắng thì có gems. Không gặp lại trong cùng vòng.
6. Đạt 750k trước hạn thì thắng.
7. JSON save cũ không có `compass` vẫn decode được.

Ngoài ra: toàn bộ test cũ vẫn qua, `verify_limits.sh` qua, `swift build` qua.
