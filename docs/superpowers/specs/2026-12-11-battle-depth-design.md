# Battle Depth — thiết kế nâng cấp gameplay (Giai đoạn 1)

Ngày: 2026-12-11 · Trạng thái: chờ duyệt

## 1. Ý định và lý do

Người chơi nhận xét gameplay quá đơn giản và muốn nó hấp dẫn hơn nhiều lần.

Đọc code cho thấy nguyên nhân nằm ở chỗ người chơi gần như không phải quyết định gì trong hai phần chiếm nhiều thời gian nhất:

- **Chiến đấu** (`CombatEngine.tick`): sau khi click chọn mục tiêu, pháo tự bắn. Kết quả là một phép chia giữa chỉ số hai bên. Mỗi trận người chơi chỉ có khoảng 3 thao tác: click mục tiêu, bấm đạn đặc biệt khi hết cooldown, và `FLEE`.
- **Phục kích** (`VoyageEngine.startVoyage`): bão và phục kích được tung xúc xắc ngay lúc click cảng đích. Hộp thoại "Sail Ho!" chỉ có một nút là vào trận.
- **Kẻ địch** chỉ khác nhau về con số (hull, guns, reload). Chúng không có hành vi riêng nên không có lý do ưu tiên mục tiêu.
- **Thắng trận** chỉ có một cách là đánh chìm hết.

"Hấp dẫn hơn 10 lần" được hiểu trong thiết kế này là: số quyết định có ý nghĩa trong một trận tăng từ khoảng 3 lên khoảng 20 trở lên, và người chơi giỏi thắng được trận mà để tự bắn thì thua.

## 2. Mục tiêu, ngoài phạm vi, điều phải tránh

**Mục tiêu**
1. Mỗi giây trong trận đều có thứ để quan sát và phản ứng.
2. Kỹ năng thắng được chỉ số: bot biết `Brace` kết thúc trận với nhiều hull hơn rõ rệt so với bot không làm gì.
3. Mỗi tàu địch là một quyết định "cướp hay đánh chìm".
4. Mỗi lần bị phục kích có lối thoát, và lối thoát nào cũng có giá.

**Ngoài phạm vi (không làm ở giai đoạn này)**
- Lái tàu tự do, gió, vị trí bắn mạn.
- Thuỷ thủ đoàn, lương thực, tinh thần, hạm đội nhiều tàu, cây kỹ năng.
- Sự kiện giữa biển có lựa chọn (Giai đoạn 2) và truy nã huyền thoại (Giai đoạn 3). Xem mục 8.
- Ảnh mới. Mọi hiệu ứng dùng `SKShapeNode`, tint màu và FX đã có.
- Cân bằng lại kinh tế, dịch ngôn ngữ, âm thanh tổng hợp mới.

**Điều phải tránh**
- Biến trận đánh thành trò bấm nhanh. Chỉ thêm 2 nút, và `Brace` có cooldown nên không spam được.
- Bắt người chơi cũ phải học lại mới qua được cốt truyện. Các trận hiện có vẫn thắng được theo cách cũ, trừ hai mối đe doạ mới nêu ở 4.3 và 4.4.
- Thêm việc vặt phải quản lý.
- Làm hỏng save cũ.

## 3. Các hướng đã cân nhắc

| Hướng | Mô tả | Đánh đổi |
|---|---|---|
| **A. Thêm quyết định vào hệ thống có sẵn** (đã chọn) | Giữ `CombatEngine` kiểu timer, thêm phòng thủ theo nhịp, cướp tàu, hành vi địch và lựa chọn trước trận. | Ít code nhất, giữ được engine deterministic và test hiện có. Không có cảm giác lái tàu. |
| B. Viết lại thành hải chiến lái tàu tự do | Tàu di chuyển theo gió, bắn theo mạn, kiểu Sid Meier's Pirates!. | Hấp dẫn nhất về lâu dài, nhưng phải thay `CombatEngine`, `NavalCombatScene` và toàn bộ test combat. Cân bằng phải làm lại từ đầu, rủi ro cao. |
| C. Thêm tầng quản lý | Thuỷ thủ, lương thực, hạm đội, cây kỹ năng. | Thêm sổ sách nhưng trận đánh vẫn là ngồi xem. Không chữa đúng chỗ đang chán. |

Chọn **A** vì nó chữa đúng chỗ thiếu quyết định với lượng code nhỏ nhất. Đây là lựa chọn của người viết thiết kế, người chơi chưa xác nhận.

## 4. Thiết kế

Mọi con số dưới đây là giá trị khởi điểm. Builder được chỉnh trong lúc viết test cân bằng, miễn giữ đúng ý đồ ghi kèm.

### 4.1 Brace for Impact — phòng thủ theo nhịp

- Phím `Space` hoặc nút `BRACE` trên HUD.
- Kích hoạt một cửa sổ **0,9 giây**. Cooldown **3,2 giây** tính từ lúc bấm.
- Loạt đạn địch trúng trong cửa sổ chỉ gây **35%** sát thương.
- Trong cửa sổ, pháo của người chơi ngừng bắn (thuỷ thủ nấp). Timer nạp đạn vẫn chạy.
- **Báo trước:** tàu địch nào có `reloadTimer ≤ 0,9` thì hiện vòng đỏ nhấp nháy. Dữ liệu đã có sẵn trong `EnemyVessel`.
- Vẫn dùng được khi đang `FLEE` và khi đang áp mạn.

Ý đồ: đấu 1 chọi 1 thì đỡ được gần hết. Đấu với 2 đến 4 tàu thì không đỡ hết được, phải chọn đỡ loạt của tàu lớn.

### 4.2 Boarding — cướp tàu thay vì đánh chìm

- Áp dụng cho tàu địch, trừ pháo đài và fireship.
- Khi hull của mục tiêu đang chọn tụt xuống **≤ 25%** (đúng ngưỡng `damageStage == 3`), pháo của người chơi tự ngừng bắn vào tàu đó trong **2 giây** và HUD hiện "She's crippled!". Cửa sổ này chỉ mở một lần cho mỗi tàu.
- Bấm `B` hoặc nút `BOARD` để áp mạn. Không bấm thì hết 2 giây pháo bắn tiếp và tàu chìm như cũ.
- Sau cửa sổ, nút `BOARD` vẫn dùng được chừng nào mục tiêu còn sống và hull ≤ 25%.
- **Áp mạn kéo dài 3 giây và không huỷ được.** Trong lúc đó:
  - toàn bộ pháo của người chơi im;
  - tàu bị áp mạn cũng ngừng bắn;
  - các tàu địch khác vẫn bắn bình thường;
  - `Brace` vẫn dùng được, đạn đặc biệt thì không.
- Xong 3 giây: tàu bị bắt (hull về 0, đánh dấu captured), tính như đã bị hạ cho điều kiện thắng và cho quest `huntPirates` / `huntNemesis`.
- **Phần thưởng cho mỗi tàu bắt được:**
  - bounty của tàu đó nhân **1,5**;
  - hàng cướp được: `guns × 2` thùng của một mặt hàng ngẫu nhiên đã mở khoá, bị giới hạn bởi chỗ trống trong khoang;
  - sửa ngay **10%** hull tối đa (ít nhất 3 điểm), ngay trong trận.
- Loot ngẫu nhiên 4–14 thùng khi thắng trận giữ nguyên như hiện tại.

Ý đồ: áp mạn lúc còn tàu khác đang bắn là đánh đổi 3 giây im pháo lấy tiền, hàng và máu. Số khẩu pháo chiếm chỗ khoang hàng nên lựa chọn "pháo hay khoang" có thêm ý nghĩa.

### 4.3 Fireship — kẻ địch có hạn chót

- Thêm `EnemyVesselKind.fireship`. Dùng ảnh `ship_pirate` tint đỏ cam cùng FX cháy có sẵn, kèm số đếm ngược.
- Hull `14 + tier × 6`, không có pháo, bounty `800 + tier × 300`.
- Có ngòi nổ **13 giây** tính từ đầu trận. Hết giờ thì lao vào: gây **30%** hull tối đa của người chơi (đỡ bằng `Brace` thì còn 35% của mức đó), fireship tự huỷ và bounty của nó bị trừ khỏi tổng.
- Đánh chìm trước khi hết giờ thì không sao. Không áp mạn được.
- Vẫn nổ nếu người chơi đang `FLEE` mà chưa thoát kịp.
- **Xuất hiện:** chỉ trong phục kích cướp biển thường, khi `tier ≥ 1` và có từ 2 tàu trở lên. Khi đó có **35%** khả năng tàu sloop cuối đội hình là fireship. Không có ở `tier 0`, không có trong trận pháo đài và trận nemesis.

Ý đồ: buộc người chơi chọn thứ tự mục tiêu, hoặc để dành `Brace` cho cú nổ.

### 4.4 Heavy broadside — loạt đạn nặng của tàu lớn

- Áp dụng cho `pirateGalleon` và `fortBastion`.
- Cứ loạt thứ 3 của chúng là loạt nặng: sát thương nhân **1,8**, báo trước dài hơn (**1,4 giây**) và vòng báo màu vàng đỏ để phân biệt.
- Đỡ bằng `Brace` thì còn khoảng 63% một loạt thường.

Ý đồ: không có thứ này thì `Brace` chỉ làm game dễ đi. Có nó thì trận lớn có nhịp và có thứ để sợ. Hệ quả là trận galleon và pháo đài nặng hơn khoảng 27% với người không đỡ. Đây là lựa chọn của người viết thiết kế.

### 4.5 Lựa chọn trước trận khi bị phục kích

Chỉ áp dụng cho phục kích cướp biển thường. Trận pháo đài và nemesis giữ một nút như cũ.

Hộp thoại "Sail Ho!" có ba nút, mỗi nút ghi rõ giá hoặc tỉ lệ:

| Lựa chọn | Kết quả |
|---|---|
| **Fight** | Vào trận như hiện tại. |
| **Pay tribute** | Mất `max(500 × (tier + 1), 15% vàng đang mang)`. Không đánh, cập cảng đích. Nút bị khoá khi không đủ vàng. |
| **Outrun** | Tỉ lệ thoát hiển thị trên nút. Thoát được thì cập cảng đích. Thất bại thì vào trận và mọi tàu địch bắn loạt đầu sau 0,4 giây. |

Tỉ lệ `Outrun` = `0,30` + `0,10` nếu tàu là sloop hoặc schooner + `0,25` nếu trait `evasiveManeuvers` + `0,20` nếu `featherLight` + `0,15` nếu có `seaMistTotem` − `0,25 × (khoang đã dùng / sức chứa)`, kẹp trong khoảng `0,10` đến `0,85`.

Vàng trong ngân hàng không bị tính vào tribute, đúng với mô tả "unplunderable at sea" đã có.

### 4.6 HUD và phản hồi

```
[pháo]            ┌ gợi ý theo ngữ cảnh ┐                      [hull]
                  └─────────────────────┘
     (địch A ◎ đỏ)    (fireship 9s)    (địch C)
              tàu của bạn

     [BRACE ␣]  [fire pots] [chain] [idol]  [BOARD B]          [FLEE]
```

- Hai nút mới nằm cùng hàng với đạn đặc biệt (`FloatingSpecialAmmoRow`), dùng lại hiệu ứng cooldown `SilhouetteReloadVeil` và có tooltip `.help`. Luôn click được bằng chuột, không bắt buộc dùng phím.
- Hộp gợi ý phía trên (đang hiện "Click on a target…") đổi nội dung theo ngữ cảnh: chưa chọn mục tiêu, lần đầu thấy vòng đỏ ("Press SPACE to brace…"), tàu vừa tê liệt ("She's crippled! Press B to board…").
- Phản hồi hình ảnh: chớp khiên và chữ "BRACED" khi đỡ trúng; dây móc và vòng tiến độ khi áp mạn; chữ "PRIZE TAKEN" và tàu mờ dần khi bắt được (không dùng animation chìm); vụ nổ lớn khi fireship lao vào.
- Âm thanh dùng lại các `SoundEffect` hiện có.
- Toàn bộ chữ trong game bằng tiếng Anh. `scripts/verify_limits.sh` cấm ký tự tiếng Việt trong `Sources`.

## 5. Ràng buộc

- **Save cũ phải load được.** Từ commit `12f878c`, Ironman lưu ngay khi bắt đầu trận, nên file save có thể chứa `CombatState`. Mọi field mới trong `CombatState` và `EnemyVessel` phải decode được khi thiếu key. `GameState.init(from:)` chỉ khoan dung ở cấp cao nhất.
- **Mỗi file tối đa 250 dòng** (`scripts/verify_limits.sh`). `CombatEngine.swift` đang 248 dòng, `NavalCombatScene.swift` 243 dòng, nên logic mới phải nằm ở file mới hoặc phải tách bớt phần cũ ra.
- **Engine deterministic.** Mọi ngẫu nhiên đi qua `SeededRandom`. Logic nằm trong `CorsairWindsCore`, không phụ thuộc UI.
- **Không tung thêm xúc xắc ở `tier 0`** trong `generatePirateAmbush`, để các test dùng seed cố định với sloop không đổi kết quả.
- Swift 6 strict concurrency, không thêm dependency.
- Trong repo đang có 4 file UI sửa dở chưa commit (`ParchmentStepperControls`, `MarketplaceView`, `ShipyardOrdnanceView`, `WarehouseView`). Không đụng vào.

## 6. Kiểm chứng

Test mới (Swift Testing, trong `Tests/CorsairWindsCoreTests`):

1. `Brace` làm giảm sát thương của loạt trúng trong cửa sổ, và cooldown chặn bấm lại.
2. Bot biết đỡ đúng nhịp kết thúc cùng một trận (cùng seed) với nhiều hull hơn rõ rệt so với bot không đỡ.
3. Tàu tụt xuống ≤ 25% thì pháo ngừng 2 giây. Áp mạn xong 3 giây thì tàu bị bắt, bounty nhân 1,5, có hàng trong khoang, hull được sửa.
4. Fireship nổ khi hết ngòi và trừ khoảng 30% hull tối đa. Bị đánh chìm trước đó thì không gây sát thương.
5. Loạt thứ 3 của galleon gây sát thương nhân 1,8.
6. `Pay tribute` trừ đúng số vàng và không có trận. `Outrun` thành công và thất bại theo seed, thất bại thì địch có loạt đầu.
7. JSON save cũ chứa `CombatState` thiếu các field mới vẫn decode được.

Ngoài ra: toàn bộ test hiện có vẫn qua (có thể phải sửa test pháo đài vì mục 4.4), `scripts/verify_limits.sh` qua, và chạy game thật để chơi thử một trận phục kích 3 tàu.

## 7. Phần để builder quyết

- Cách tách file để giữ giới hạn 250 dòng.
- Tên field, tên event hình ảnh mới và cách vẽ từng hiệu ứng.
- Sau khi `Pay tribute` hoặc `Outrun` thành công, tàu trên hải đồ chạy tiếp tới cảng hay chuyển thẳng sang màn cảng. Chuyển thẳng là đủ.
- Chỉnh con số trong phạm vi ý đồ đã ghi.
- Cập nhật `CHANGELOG.md` và bảng tính năng trong `README.md`.

## 8. Lộ trình sau giai đoạn này

Hai giai đoạn sau là dự án riêng, sẽ thiết kế riêng khi tới lượt.

- **Giai đoạn 2 — Chuyến đi có quyết định.** Sự kiện giữa biển có 2 đến 3 lựa chọn kèm rủi ro (xác tàu trôi, bão chắn đường, tuần tra hải quan, tàu chở lương của Syndicate…), dùng lại `StoryScene` và `StorySceneOverlayView`.
- **Giai đoạn 3 — Mục tiêu dài hạn.** Bảng truy nã thuyền trưởng huyền thoại ở Governor (đã có trong mục "Planned for 1.0.0" của changelog), mỗi tên có luật chơi riêng và phần thưởng relic.
