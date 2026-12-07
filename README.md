# ZUS 1.4.63 (gói com.anhdang.zalounseen)

Tweak chích vào Zalo trên máy đã jailbreak: đọc tin nhắn mà bên kia không thấy
"đã xem" — đoạn chat vẫn giữ chữ đậm như chưa đọc — kèm tắt "đang nhập...",
chặn "đã nhận", chống thu hồi, ẩn đã xem Story và bộ công cụ danh bạ riêng.

## Cập nhật 1.4.63

Mượt hơn khi bật log — ghi log đệm bất đồng bộ (giữ nguyên 100% bộ code hoàn chỉnh của 1.4.62, chỉ thay ruột đường ống ghi log):

- Trước đây mỗi dòng log gỡ lỗi là một lần mở file–ghi–đóng đồng bộ ngay trên luồng gọi: bật "Ghi log gỡ lỗi" là mở đoạn chat phải chờ đĩa vài chục lần, file ZUS.log từng phình tới ~60MB mà máy vẫn chậm dù mọi cơ chế đã chuẩn. Anh chốt giữ log bật + giữ nguyên bộ code, nên bản này chỉ đổi đường ghi ("cách 1").
- Nay ZUSLog định dạng dòng như cũ rồi đẩy vào một hàng đợi nối tiếp riêng (`com.anhdang.zus.log`, mẫu hàng đợi kho 1.4.47) và trở về ngay — luồng gọi không bao giờ chờ đĩa. Khâu xả trên hàng đợi ghi theo đợt (đủ 50 dòng hoặc ~0,3 giây kể từ dòng chờ lâu nhất), mở file một lần cho cả đợt; app vào nền / sắp thoát cũng xả đệm.
- Quá 2000 dòng đang chờ thì bỏ dòng log mới (đếm số đã bỏ, ghi một dòng chú thích ở đợt xả kế) — thà mất log chứ không làm chậm máy. File vượt ~5MB thì cắt đầu file giữ ~4MB mới nhất ở ranh giới dòng.
- Nội dung + định dạng từng dòng log, mọi điểm gọi, công tắc "Ghi log gỡ lỗi" và toàn bộ cơ chế (45 cửa, chống thu hồi cơ chế A, đếm ngược, làm mờ danh sách, kho thu hồi, Anonymous) giữ nguyên không đổi một dòng — đối chiếu diff chỉ có vùng ghi log + phiên bản. Đánh đổi duy nhất: app sập cứng bất ngờ có thể mất tối đa ~0,3 giây dòng log lũ cuối chưa kịp xả.

## Cập nhật 1.4.62

Thống nhất một lần — chống thu hồi quay về cơ chế A đã chứng minh của 1.4.55 (giữ nguyên bộ code hoàn chỉnh của 1.4.61 ngoài vùng chống thu hồi):

- Sáu vòng thử nghiệm cơ chế B/C ở 1.4.56–1.4.61 (cho Zalo thu hồi thật trong dữ liệu rồi hiện lại bản sao đã cất) đều thua trên máy thật, log ZUS14–ZUS20: cửa parser không bao giờ thấy item trong trạng thái đã thu hồi; cửa thay thế item nổ quá sớm — cả hai item đều không có mã và vẫn mang nguyên văn; lưới hiển thị không bao giờ nhìn thấy item sau khi Zalo dựng lại từ hàng dữ liệu. Không còn điểm bám đã kiểm chứng cho hướng B/C.
- Bản này gỡ toàn bộ mã thử nghiệm B/C trong một lần: nhả cửa parser tin chữ (1.4.56), nhánh cất-rồi-gọi-gốc ở cửa viết-lại (1.4.56), nhả cửa ghi DB + sổ phán quyết chuyển tay + ghi sổ hai mã (1.4.57–1.4.60), giữ tin ở cửa parser (1.4.60), khâu khôi phục C + lượt gắn huy hiệu ở lượt hiển thị (1.4.58–1.4.60), hai khâu pháp chứng cửa thay thế + im lặng hiển thị (1.4.61).
- Đặt lại nguyên vẹn cơ chế A của 1.4.55: chặn lệnh thu hồi ngay tại các cửa, ghi nội dung gốc trở lại entity đúng khuôn ghi có điều kiện 1.4.35, viên đỏ "Đã thu hồi" do lượt hiển thị gắn theo sổ huy hiệu tin chữ (có chốt chặn mã rác + dọn sổ của 1.4.55). Vùng chống thu hồi được đối chiếu giống hệt từng byte với bản 1.4.55 đã chạy đúng trên máy anh.
- Media giữ nguyên (vẫn là cơ chế A từ đầu); đếm ngược, làm mờ danh sách, kho thu hồi, Anonymous và mọi tính năng khác giữ nguyên 1.4.61.

## Cập nhật 1.4.61

Pháp chứng cửa thay thế item — CHỈ GHI LOG, không đổi hành vi (giữ nguyên bộ code hoàn chỉnh của 1.4.60 ngoài đúng hai khâu ghi log):

- Log máy thật của 1.4.60 (ZUS18, phiên 12:40, tự thu hồi 12:42:57 mã 8569602033932): chuỗi cửa chạy thông lần nữa (giữ tin ngay tại cửa thu hồi có log, cửa ghi DB nhả theo phán quyết + ghi sổ hai mã, lượt gắn huy hiệu có chạy cho một tin cũ) nhưng tin vẫn biến mất — khâu giữ ở cửa parser chạy 0 lần cả phiên: sau thu hồi, item không quay lại cửa parser trong trạng thái đã thu hồi. Giả thuyết "mọi lần dựng lại tin đều qua cửa parser" đã chết; Zalo dựng lại item hiển thị từ hàng dữ liệu qua một đường khác, và khâu khôi phục ở lượt hiển thị im lặng tới phiên thứ ba liên tiếp.
- Điểm pháp chứng 1 — cửa thay thế item: móc viết-lại ở BaseChatTVC.provider:didUndoItem:replaceByNewItem: đã gắn từ 1.4.26 (thân móc hiện chỉ nuốt undo ở tầng hiển thị cho media đã ghi sổ, còn lại cho gốc chạy nguyên — với tin chữ là đường cho-qua thuần tuý) nhưng chưa bao giờ ghi một lần chạy. Bản này ghi một dòng "pháp chứng thay thế:" mỗi lần cửa nổ, chạy trước mọi quyết định của móc: mã item cũ + mã item mới (chuỗi trích mã phía item của pháp chứng, qua chốt hợp lệ), trạng thái chữ của hai entity (độ dài + có phải dòng thu hồi + 30 ký tự đầu), cờ isMessageUndoOrDelete của item mới, bản sao theo mã item mới có trong tầm tay hay không (kho riêng → kho thu hồi, ghi rõ nguồn) và chữ item mới có bằng bản sao không. Chỉ đọc phòng thủ, không ghi gì, không đổi giá trị trả về.
- Điểm pháp chứng 2 — im lặng phía hiển thị: ở cuối nhánh tin chữ của móc hiển thị (sau khâu khôi phục C và lượt gắn huy hiệu), tin có mã hợp lệ đã ghi sổ huy hiệu mà trên ô vẫn không có viên đỏ (tìm theo tag 0x5A555242 trong cây con của ô, đúng cách móc tái dùng vẫn tìm) thì ghi một dòng "pháp chứng hiển thị:" cho mỗi mã trong phiên, kèm trạng thái chữ entity (placeholder / bằng bản sao / khác) và có bản sao hay không — để biết lưới hiển thị đang nhìn thấy trạng thái nào khi nó im lặng.
- Mọi cơ chế của 1.4.60 — giữ tin tại cửa thu hồi, phán quyết chuyển tay + cửa ghi DB, giữ tin ở cửa parser, lượt gắn huy hiệu, khâu khôi phục C — giữ nguyên từng dòng; media, đếm ngược, làm mờ danh sách, kho thu hồi, Anonymous giữ nguyên. Kết quả pháp chứng của bản này quyết định vòng sau có xây ở cửa thay thế hay không.

## Cập nhật 1.4.60

Cơ chế C tin chữ — giữ tin thêm ở cửa parser + lượt gắn huy hiệu cho tin đã giữ + ghi sổ hai mã ở cửa ghi DB (giữ nguyên bộ code hoàn chỉnh của 1.4.59 ngoài đúng ba điểm):

- Log máy thật của 1.4.59 (ZUS17, phiên 10:47, tự thu hồi 10:48:33) chốt chuỗi cơ chế đã chạy thông lần đầu: log "đã giữ tin ngay tại cửa thu hồi (id=8569610641155)", cửa ghi DB "đã đánh giá (kết quả=nhả, lý do=phán quyết chuyển tay)" và đã nhả thật — nhưng tin vẫn biến mất khỏi màn hình: dữ liệu đã ghi thu hồi thật nên Zalo dựng lại item từ hàng dữ liệu ngay sau lệnh thu hồi, đè mất entity mà cửa viết-lại vừa vá; khâu hiển thị (lưới đỡ của ca này) im lặng hoàn toàn sau sự kiện (0 dòng). Nội dung không mất khỏi máy — kho thu hồi vẫn giữ tin đó dưới mã thật 8569610641155.
- Điểm sửa 1 — giữ tin ở cửa parser (tin chữ): ngay sau khi cửa parser của MessageTableItem (updateUndoWithParser:) chạy gốc xong, nếu item đang ở trạng thái thu hồi (chữ entity là dòng thu hồi hoặc cờ isMessageUndoOrDelete bật) mà kho riêng/kho thu hồi có bản sao theo mã phía item thật thì ghi ngay bản sao vào entity của item đúng khuôn ghi có điều kiện 1.4.35; nguồn là kho thu hồi thì cất thêm vào kho riêng theo mã đó, và ghi mã vào sổ huy hiệu tại chỗ. Mọi lần dựng lại tin — thu hồi trực tiếp lẫn nạp từ dữ liệu khi mở app — đều đi qua cửa này nên bản giữ được áp lại mỗi lần dựng.
- Điểm sửa 2 — lượt gắn huy hiệu riêng ở khâu hiển thị: tin có mã trong sổ huy hiệu + có bản sao đã cất + chữ entity đang bằng đúng bản sao thì gắn viên đỏ "Đã thu hồi" (chỉ gắn, không ghi chữ). Trước đây mọi nhánh gắn huy hiệu đều chờ chữ là dòng thu hồi nên tin đã giữ tại cửa không bao giờ được gắn.
- Điểm sửa 3 — cửa ghi DB ghi sổ theo cả hai mã: khi nhả theo phán quyết chuyển tay, cửa ghi sổ + cất bản sao theo CẢ HAI tham số mã số (tham số 2 và 3) qua chốt hợp lệ — log ZUS17 chốt tham số mang tên undoGlobalId hoá ra chứa mã client (1796608490417) trong khi mã toàn cục thật của tin là 8569610641155.
- Media giữ nguyên cơ chế cũ từng dòng; đếm ngược, làm mờ danh sách, kho thu hồi, Anonymous và mọi tính năng khác giữ nguyên 1.4.59.

## Cập nhật 1.4.59

Cơ chế C tin chữ — giữ tin ngay tại cửa thu hồi + phán quyết chuyển tay cho cửa ghi DB (giữ nguyên bộ code hoàn chỉnh của 1.4.58 ngoài đúng hai điểm):

- Log máy thật của 1.4.58 (ZUS16, phiên 08:15, hai lần tự thu hồi 08:15:54 + 08:16:17) chốt cả hai khâu của cơ chế C đều không tới đích: (1) cửa ghi cơ sở dữ liệu vẫn chặn — nhưng log đánh giá mới đã kết án được đúng chốt: "kết quả=chặn, lý do=entity là media" cho đúng sự kiện cửa viết-lại báo media=0 (tin chữ) — cửa ghi DB tự phân loại entity ở trạng thái SAU thu hồi (đã bị lệnh thu hồi biến đổi) nên đọc sai; (2) khâu hiện bản sao ở lượt hiển thị chạy 0 lần trên trạng thái sống sau thu hồi (phiên không có lần mở lại app nào sau thu hồi, nên ca nạp-lạnh nó nhắm tới chưa từng diễn ra).
- Điểm sửa 1 — giữ tin ngay tại cửa viết-lại (tin chữ): chụp nội dung gốc từ entity TRƯỚC khi gọi gốc, theo đúng thứ tự nguồn cũ (originTextRecallMsg → kho riêng → chữ hiện tại của entity) — không cần mã tin, nên ca mã rác của tin tự thu hồi hết đường gây lỗi. Cho Zalo áp thu hồi thật xong, GHI NGAY nội dung gốc trở lại entity trong bộ nhớ, đúng khuôn ghi có điều kiện 1.4.35/1.4.55 (chỉ ghi khi chữ thật sự đổi, xoá mentionString/rtfString, set needUpdateSize khi đổi) — chính khâu giữ đã chứng minh từ 1.4.26. Không chụp được nội dung gốc thì không ghi gì cả. Dữ liệu bền của Zalo vẫn ghi thu hồi thật nhờ các cửa đã nhả; phần ghi này chỉ nằm trong bộ nhớ.
- Điểm sửa 2 — phán quyết chuyển tay: cửa viết-lại đăng ký phán quyết chữ/media (kèm nội dung gốc của tin chữ) vào một sổ nhỏ (tối đa 64 mục, khoá bằng con trỏ entity, mọi truy cập qua một khoá @synchronized riêng) cho MỌI lần thu hồi. Cửa ghi DB tra sổ TRƯỚC: trúng phán quyết tin chữ thì nhả — gọi gốc nguyên 5 tham số — rồi cất bản sao vào kho riêng + ghi sổ huy hiệu theo mã thu hồi THẬT undoGlobalId (tham số 2, số nguyên theo mã hoá đã kiểm chứng, không đụng như đối tượng); trúng phán quyết media thì giữ chặn như cũ; trượt phán quyết thì đi đường tự phân loại của 1.4.58 như cũ, và log đánh giá ghi rõ đi đường nào ("phán quyết chuyển tay từ cửa thu hồi" hay "tự phân loại — không có phán quyết chuyển tay").
- Khâu hiển thị cơ chế C của 1.4.58 giữ nguyên từng dòng, làm đường nạp-lạnh: mở app lại, entity nạp từ dữ liệu là dòng thu hồi, khâu đó ghi lại bản sao từ kho riêng/kho thu hồi và gắn viên đỏ.
- Media và mọi tính năng khác — đếm ngược, làm mờ danh sách, kho thu hồi, Anonymous, cửa parser tin chữ đã nhả ở 1.4.56, hàm đọc kho 1.4.57, khâu cất-bản-sao-rồi-gọi-gốc ở cửa viết-lại — giữ nguyên 1.4.58.

## Cập nhật 1.4.58

Cơ chế C (lai) cho tin chữ — thu hồi thật trong dữ liệu Zalo + hiện bản sao bằng ghi vào entity lúc hiển thị (anh chốt cách C 2026-12-07 08:00–08:01):

- Log máy thật của 1.4.57 (ZUS15, phiên 07:02) chốt cả hai điểm sửa của 1.4.57 đều không kích hoạt: cửa ghi cơ sở dữ liệu vẫn "ĐÃ CHẶN" lúc 07:03:07 và không có dòng "nhả cửa ghi DB" nào trong phiên; khâu thay chữ trên nhãn bong bóng chạy 0 lần.
- Điểm sửa 1 — cửa ghi DB: chẩn đoán từ code cho thấy cửa này do ZUSHook5 phục vụ (bảng trắng argc=5 → bộ phân phối chọn ZUSHook5; log lắp móc trên máy thật xác nhận đã móc, enc v56@0:8@16q24q32q40@?48), và cổng ngoài chắc chắn đã qua — cửa bị chặn qua đúng nhánh active ở cuối ZUSHook5, khâu nhả cửa parser cùng cổng (active + công tắc viết-lại) đã chạy cùng phiên lúc 07:02:23. Nhánh nhả của 1.4.57 vì vậy chết ở một trong hai chốt trong không có dòng log nào: phép so con trỏ self == (id)NSClassFromString(@"UndoChatProcessor"), hoặc nhánh entity (tham số 1 rỗng / bộ phân loại media trả media / lỗi bị @catch nuốt im lặng). Bản này viết lại nhánh nhả tại đúng ZUSHook5: khớp lớp nhận theo đúng bản chất hàm class (self là đối tượng Class — khớp khi bằng con trỏ HOẶC bằng tên lớp), giữ nguyên cổng và phân loại tin chữ bằng bộ phân loại của cửa viết-lại trên entity, và thêm log đánh giá MỘT LẦN mỗi phiên — "chống thu hồi C: cửa ghi DB — đã đánh giá (kết quả=…, lý do=…)" — để log máy thật sau kết án được đúng chốt. Media ở cửa này giữ nguyên chặn.
- Điểm sửa 2 — hiển thị: xoá hẳn khâu săn nhãn/thay chữ trên nhãn (hàm tìm nhãn bong bóng bị gỡ) — bằng chứng dump 1.4.51 cho thấy nhãn chữ chính không có khung thật trong ô tại thời điểm hiển thị. Thay bằng cơ chế C: tại lượt hiển thị, tin chữ đang ở trạng thái thu hồi (chữ entity là dòng thu hồi, hoặc cờ isMessageUndoOrDelete trên item bật mà có bản sao và chữ hiện tại khác bản sao) thì ghi nội dung gốc vào entity trong bộ nhớ theo đúng kỷ luật ghi có điều kiện 1.4.35 (chỉ ghi khi chữ thật sự đổi, xoá mentionString/rtfString, set needUpdateSize khi đổi để ô tự đo lại) — Zalo tự vẽ lại bong bóng từ entity nên cỡ bong bóng và định dạng do Zalo lo. Nguồn bản sao như 1.4.57: kho riêng của lớp viết-lại trước, hụt thì kho thu hồi. Ghi xong ghi mã vào sổ huy hiệu tin chữ ngay tại chỗ + gắn viên đỏ "Đã thu hồi" bằng đúng hàm sẵn có. Ghi chỉ ở bộ nhớ, ZUS không ghi gì xuống dữ liệu bền: tắt tweak mở lại, tin hiện đúng dòng thu hồi mặc định mà Zalo đã ghi thật.
- Media và mọi tính năng khác — đếm ngược, làm mờ danh sách, kho thu hồi, Anonymous, cửa parser tin chữ đã nhả ở 1.4.56, khâu cất-bản-sao-rồi-gọi-gốc ở cửa viết-lại, hàm đọc kho 1.4.57 — giữ nguyên 1.4.57.

## Cập nhật 1.4.57

Cơ chế B tin chữ — hiện bản sao từ kho thu hồi + nhả cửa ghi cơ sở dữ liệu (anh duyệt 2026-12-07 06:50 sau chẩn đoán từ log ZUS14):

- Log máy thật của 1.4.56 (ZUS14) chốt cả 3 lần thu hồi anh test (00:58:13, 00:58:35, 06:45:46) đều là tự thu hồi và đều ghi "id=không mã" ở cửa viết-lại: mã phía entity của tin tự thu hồi là mã rác, nên 1.4.56 không cất được bản sao cũng không ghi được sổ dưới mã dùng được — cửa cho gốc chạy, khâu hiển thị không có gì để hiện (0 lần "đã hiện bản sao"). Nội dung không mất: kho thu hồi đã cất sẵn các tin đó dưới mã phía item thật (khoá id:8563888873843, id:8563837134092…).
- Điểm sửa 1 — khâu hiển thị cơ chế B tra nội dung gốc theo mã tin của chính tin đó, theo thứ tự: kho riêng của lớp viết-lại (bản sao cửa thu hồi cất) trước, hụt thì đọc thẳng kho thu hồi. Tra được từ nguồn nào cũng thay chữ trên nhãn bong bóng + gắn viên đỏ như cũ, và ghi mã vào sổ huy hiệu tin chữ ngay tại chỗ để các lượt hiển thị sau đi đường nhanh. Hàm đọc kho chỉ đọc (đúng đường đọc màn hình Kho thu hồi vẫn dùng), không sửa một dòng ghi/cất nào của kho.
- Điểm sửa 2 — nhả cửa ghi cơ sở dữ liệu của thu hồi: UndoChatProcessor.updateDBUndoWithChatEntity:undoGlobalId:undoClientId:fromSrc:completion: ở 1.4.56 vẫn bị chặn (log ZUS14 dòng 470047-470048) nên lệnh thu hồi không ghi xuống dữ liệu của Zalo. Bản này nhả đúng cửa đó cho riêng tin chữ — phân loại media/chữ bằng đúng bộ phân loại của cửa viết-lại chạy trên entity (tham số 1, đã kiểm chứng là đối tượng theo mã hoá v56@0:8@16q24q32q40@?48; các tham số số nguyên và block hoàn tất được chuyển nguyên vẹn) — để thu hồi ghi thật vào dữ liệu Zalo. Thu hồi media ở cửa này giữ nguyên chặn; cửa MSDataCoordinator.handleRecallMessageNotification: giữ nguyên chặn.
- Media và mọi tính năng khác — đếm ngược, làm mờ danh sách, kho thu hồi, Anonymous, cửa parser tin chữ đã nhả ở 1.4.56, khâu cất-bản-sao-rồi-gọi-gốc ở cửa viết-lại — giữ nguyên 1.4.56. Tin đến bị thu hồi theo cơ chế B vẫn chưa có bằng chứng máy thật (cả 3 lần test 1.4.56 đều là tự thu hồi); khâu tra kho dùng chung một đường cho cả hai chiều.

## Cập nhật 1.4.56

Cơ chế B cho tin chữ — thu hồi THẬT trong dữ liệu Zalo, hiện bản sao đã cất ở tầng view (anh chốt cơ chế B 2026-12-07 00:39: "làm tin chữ, media bỏ đi"):

- Bản 1.4.55 và mọi bản trước dùng cơ chế A: cửa viết-lại nuốt lệnh thu hồi nên dữ liệu Zalo trên máy không bao giờ ghi nhận đã thu hồi — test tắt-tweak của anh cho thấy tin hiện lại như chưa từng thu hồi. Bản này đổi hẳn cho tin chữ: cửa viết-lại chỉ cất bản sao nội dung gốc vào kho riêng + ghi mã vào sổ huy hiệu tin chữ, rồi gọi gốc luôn để Zalo tự áp thu hồi thật vào dữ liệu của nó; cửa parser của đúng lớp tin chữ MessageTableItem (updateUndoWithParser:) cũng được nhả theo cùng cơ chế (khâu cất kho chạy trước y như cũ, mọi cửa và lớp item khác giữ nguyên chặn).
- Khi tweak bật, lượt hiển thị ô chat tra mã tin: mã có trong sổ + có bản sao đã cất + bong bóng đang là dòng thu hồi của Zalo thì ZUS thay chữ trên nhãn bong bóng bằng bản sao (chỉ ở tầng view — không sửa dữ liệu Zalo) và gắn viên đỏ "Đã thu hồi" như trước. Tắt tweak hoặc gỡ tweak, mở lại Zalo: tin hiện đúng dòng thu hồi mặc định của Zalo — vì thu hồi nay là thật trong dữ liệu của Zalo.
- Media giữ nguyên cơ chế cũ từng dòng (theo đúng lời anh bỏ media khỏi vòng này). Mọi tính năng khác — đếm ngược, làm mờ danh sách, kho thu hồi, Anonymous — không đổi so với 1.4.55.
- Giới hạn nói trước: tin nào bóc mã ở cửa viết-lại ra mã rác thì không cất được bản sao (cửa không có tay nắm item) — các tin đó thu hồi thật và hiện dòng mặc định của Zalo; nếu không tìm thấy nhãn bong bóng trong ô thì chỉ ghi log, không thay chữ.

## Cập nhật 1.4.55

Bản SỔ HUY HIỆU TIN CHỮ — CHẶN MÃ RÁC "0" + DỌN MÃ RÁC ĐÃ LƯU, theo hướng anh duyệt 2026-12-06 23:29 (giữ nguyên bộ code hoàn chỉnh của 1.4.54 từng dòng — đếm ngược, logic 45 cửa chặn, kho thu hồi + cất sớm tin đi, toàn bộ làm mờ danh sách, pháp chứng 1.4.51, và lớp viết-lại ngoài đúng ba hàm của sổ huy hiệu tin chữ).

Xuất phát điểm từ máy thật 1.4.54 (log ZUS12, phiên 23:06:41): anh báo huy hiệu đỏ `Đã thu hồi` hiện lên **mọi** tin nhắn. Log chốt nguyên nhân tận gốc: dòng ghi sổ ghi đúng mã `"0"` (`đã ghi sổ huy hiệu tin chữ 0`; các dòng khôi phục cũng `id=0`). Khâu bóc mã ở cửa thu hồi cho tin của chính anh sập về 0 (object bọc `MessageId` / khoá dự phòng cho 0, các nhánh `NSNumber` của bộ bóc vỏ `ZUSVaultUnwrapID` không có chốt chống 0), mã rác `"0"` lọt vào sổ bền `RecalledTextIds.plist`; tới lượt hiển thị, rất nhiều entity cũng bóc ra `"0"` nên phép tra sổ khớp khắp nơi. Tin đến khôi phục mang mã thật 13 số (`8565753618831`, `8566385844323`) và không bị ảnh hưởng; việc giữ nội dung khi thu hồi **không phụ thuộc mã** nên không tin nào bị mất — lỗi chỉ nằm ở khâu gắn huy hiệu mà 1.4.54 mới đưa vào.

Một điểm việc duy nhất, nằm gọn trong ba hàm của sổ huy hiệu tin chữ (`ZUSRewriteLoadTextIds` / `ZUSRewriteRecordTextId` / `ZUSRewriteIsRecordedText`):

- **Chốt hợp lệ** `ZUSRewriteTextIdValid`: mã chỉ hợp lệ khi là chuỗi số thuần ASCII, dài ≥ 6 ký tự, và không toàn số 0. `"0"`, `""`, `"000000"`, mã ngắn hay lẫn ký tự lạ đều là rác.
- **Ghi sổ**: mã rác thì bỏ ngay, không ghi tập, không ghi đĩa.
- **Tra sổ**: mã trích ra là rác thì trả KHÔNG ngay, dù sổ có chứa nó hay không.
- **Nạp sổ**: sau khi nạp, quét bỏ mọi mã rác đã lỡ lưu từ các bản trước; có dọn thì ghi lại `RecalledTextIds.plist` sạch và log một lần `viết-lại: sổ huy hiệu tin chữ đã dọn <n> mã rác`. Khâu dọn chạy trong cùng `dispatch_once` của lần nạp, kỷ luật `@synchronized` trên chính tập giữ nguyên.

Chuỗi trích mã dùng chung (`ZUSVaultUnwrapID` / `ZUSVaultEntityID` / `ZUSRewriteMessageId`), hàm huy hiệu `ZUSRewriteApplyBadge`, mọi đường media (sổ/ghi/hiển thị/provider), logic khôi phục và toàn bộ phần còn lại **không đổi một dòng**. Giới hạn nói trước: tin tự thu hồi nào bóc mã ra `"0"` thì nội dung vẫn được giữ nguyên nhưng tạm chưa có huy hiệu (không có mã thật để đối chiếu) — muốn gắn cả những tin đó phải lấy mã từ phía item như kho thu hồi đang dùng, để vòng sau nếu anh cần.

## Cập nhật 1.4.54

Bản TIN CHỮ ĐÃ THU HỒI MANG HUY HIỆU ĐỎ + BONG BÓNG SẠCH, theo hướng anh duyệt 2026-12-06 22:52 (yêu cầu cứng của anh, lặp hai lần: tin đã thu hồi **vẫn phải hiện nội dung** — huy hiệu là phần cộng thêm, không bao giờ thay thế nội dung; giữ nguyên bộ code hoàn chỉnh của 1.4.53 từng dòng — đếm ngược, logic 45 cửa chặn, kho thu hồi + cất sớm tin đi, toàn bộ làm mờ danh sách, pháp chứng 1.4.51, và lớp viết-lại ngoài đúng các điểm dưới đây).

Xuất phát điểm từ máy thật 1.4.53: chuỗi thu hồi đã khép kín cả hai phía (nội dung tin chữ ở nguyên sau thu hồi, cả tin đến lẫn tự thu hồi), nhưng dấu thu hồi của tin chữ chỉ là thẻ chữ thường `[Tin nhắn đã bị thu hồi]` nối đuôi trong bong bóng — còn huy hiệu đỏ `Đã thu hồi` (viên đỏ ở góc trên-phải của ô, hàm `ZUSRewriteApplyBadge` của lớp viết-lại) xưa nay chỉ gắn cho tin **media** qua móc hiển thị (entity là media + mã có trong sổ media) và móc provider. Anh chốt: tin chữ cũng phải mang huy hiệu đỏ đó, bong bóng chỉ hiện nội dung gốc sạch.

Ba điểm việc, tất cả trong lớp viết-lại:

1. **Sổ huy hiệu tin chữ** — bản song song của sổ media sẵn có (`gRewriteMediaIds` / `RecalledMediaIds.plist`): tập riêng `gRewriteTextIds`, file riêng `RecalledTextIds.plist` trong cùng thư mục `Application Support/ZUS`, nạp một lần bằng `dispatch_once` (bài 1.4.47) ngay lúc lắp lớp viết-lại, khoá `@synchronized` trên chính tập (đúng kỷ luật khoá của sổ media), chỉ ghi đĩa khi có mã mới; sổ media không có trần/khử nên sổ này cũng vậy. Trong nhánh tin chữ của `ZUSRewriteUpdateUndo`, sau mỗi lần khôi phục thành công (cả tin đến lẫn tự thu hồi), mã tin được ghi vào sổ này, kèm dòng log thưa `viết-lại: đã ghi sổ huy hiệu tin chữ <mid>`.
2. **Móc hiển thị gắn huy hiệu cho tin chữ** — `ZUSRewriteDisplay` thêm một nhánh: entity **không phải media** mà mã có trong sổ huy hiệu tin chữ thì gọi nguyên `ZUSRewriteApplyBadge(rcv)` — hàm huy hiệu không sửa một dòng, nhánh media giữ nguyên từng dòng. Kỷ luật chỉ-gắn như đường media: không thêm logic gỡ nào; huy hiệu được gỡ khi ô tái dùng bởi móc `prepareForReuse` sẵn có. Cửa thu hồi chỉ nhận entity, **không có tay nắm item/cell** (đường media ở cửa này cũng chỉ ghi sổ — gắn ngay chỉ có ở móc provider vốn nhận item), nên huy hiệu do lượt hiển thị gắn; khôi phục có set `needUpdateSize` khi chữ đổi nên ô hiển thị lại ngay sau khôi phục.
3. **Bong bóng sạch** — chữ ghi vào entity nay là **nguyên nội dung gốc** (`display = original`), bỏ hẳn phần nối đuôi `\n[Tin nhắn đã bị thu hồi]`. Mọi bước khôi phục còn lại giữ nguyên từng dòng: thứ tự nguồn nội dung (`originTextRecallMsg` → kho riêng `ZUS.rewrite.original.<mid>` → chữ hiện tại của entity), `ZUSRewriteStoreOriginal`, xoá cache mention/RTF, kỷ luật 1.4.35 (chỉ ghi + set `needUpdateSize` khi chữ thật sự đổi — phép so sánh không đổi câu chữ, nay so chữ hiện tại của entity với nguyên văn sạch). Không bóc được nội dung gốc nào thì vẫn để Zalo xử lý như cũ — không bao giờ ghi bong bóng rỗng.

## Cập nhật 1.4.53

Bản KHÉP KÍN TỰ THU HỒI TIN CHỮ, theo hướng anh duyệt 2026-12-06 22:15 (ngoại lệ duy nhất chạm lớp viết-lại, đúng một nhánh của nó; mọi thứ khác giữ nguyên bộ code hoàn chỉnh của 1.4.52 từng dòng — đếm ngược, logic 45 cửa chặn, kho thu hồi + cất sớm tin đi của 1.4.52, toàn bộ làm mờ danh sách, pháp chứng 1.4.51 — ngoài hai bucket dưới đây không đổi một dòng).

Chẩn đoán từ code ở vòng 1.4.52: cửa `UndoChatProcessor.updateUndoMessageContent:` của lớp viết-lại **cố ý cho qua tin tự thu hồi** ngay đầu hàm `ZUSRewriteUpdateUndo` — `ZUSRewriteOwnRecall(entity)` đúng thì gọi gốc và trả về, trước mọi logic khôi phục ("Tin do CHÍNH mình thu hồi: để Zalo xử lý như gốc"). Log máy thật ZUS11 (phiên 21:16:47) khớp: cửa chạy hai lần lúc 21:22:15 và 21:23:27 với cờ tự thu hồi = 1, media = 0 — và cả hai bong bóng đều chỉ còn thẻ, mất nội dung, vì lệnh thu hồi được áp thật. Phía tin đến thì luồng khôi phục vốn đã chạy đúng từ 1.4.34: nội dung gốc + `\n[Tin nhắn đã bị thu hồi]`.

Phần việc duy nhất: sửa đúng nhánh tự thu hồi đó — tự thu hồi **media vẫn cho qua như cũ** (gọi gốc, trả về); tự thu hồi **tin chữ** thì không gọi gốc ở nhánh nữa mà **chảy tiếp xuống luồng khôi phục chung**: cùng thứ tự nguồn nội dung gốc (`originTextRecallMsg` → kho riêng `ZUS.rewrite.original.<mid>` của lớp viết-lại → chữ hiện tại của entity — ngay tại cửa, trước khi gốc chạy, vẫn là nguyên văn), cùng thẻ, cùng nuốt lệnh thu hồi, cùng sổ chống xử lý lặp của lớp viết-lại. Dự phòng an toàn **có sẵn trong luồng chung**: không bóc được mã tin, hoặc không xác định được nội dung gốc nào (mọi nguồn đều rỗng/dòng thu hồi), thì gọi gốc để Zalo xử lý như cũ — đường khôi phục không bao giờ ghi bong bóng rỗng hay chỉ-có-thẻ. Khôi phục thành công cho tin tự thu hồi ghi dòng riêng `viết-lại: đã giữ bong bóng tin TỰ thu hồi (id=…)`; dòng log chạy cửa sẵn có (vốn đã ghi cờ tự thu hồi) giữ nguyên. Chuỗi nay khép kín cả hai phía: gửi → cất sớm (1.4.52) → thu hồi → bong bóng ở nguyên + thẻ đỏ.

## Cập nhật 1.4.52

Bản KHO THU HỒI CẤT CẢ TIN ĐI, theo hướng anh duyệt 2026-12-06 21:58 (giữ nguyên bộ code hoàn chỉnh của 1.4.51 từng dòng — đếm ngược, logic 45 cửa chặn, đồng bộ luồng kho 1.4.47, toàn bộ làm mờ danh sách, lớp viết-lại kèm thẻ `[Tin nhắn đã bị thu hồi]` và móc `UndoChatProcessor.updateUndoMessageContent:` của nó, pháp chứng 1.4.51 — ngoài hai bucket dưới đây không đổi một dòng).

Chẩn đoán từ code + log ZUS11 (phiên 21:16:47): khâu cất kho `ZUSVaultCapture` **chỉ có một điểm gọi** — `ZUSNoteBlocked` khi một cửa thu hồi (nhóm 4) bị chặn trên một `*TableItem` — và trong khâu cất **không có điều kiện người gửi nào**; điểm mù nằm ở điểm gọi: kho chỉ cất ở thời điểm thu hồi/nạp lại. Anh tự gửi tin lúc ~21:22:05 rồi thu hồi lúc 21:22:15: cửa viết-lại `updateUndoMessageContent:` chạy (cờ tự thu hồi = 1) và các cửa parser bị chặn, nhưng **không có dòng cất kho nào** — vì cửa entity đã chạy gốc trước và thay nội dung trên item, tới lượt khâu cất thì trích rỗng, im lặng trả về. Một tin gửi và thu hồi trọn trong cùng một phiên mở đoạn chat không bao giờ qua điểm gọi cất khi nội dung còn nguyên.

Phần việc duy nhất: **cất sớm qua cửa hiển thị** — móc riêng thứ ba trên `ALChatTableItemCell.displayTalkTableItem:shouldRetryDownload:` (cùng mẫu kiểm chữ ký `"@B"` như hai móc sẵn có của lớp viết-lại và của pháp chứng bong bóng; hai móc đó giữ nguyên từng dòng): gọi gốc trước, rồi cất tin chữ vừa hiện lên qua đúng `ZUSVaultCaptureImpl` — cùng chuỗi trích mã (khoá khớp khoá cửa viết-lại tra: trên Zalo 26.x `messageId` của entity là object bọc nên cả hai đường đều rơi về `ZUSVaultEntityID`), cùng kho prefs, cùng hàng đợi nối tiếp của kho (1.4.47), cùng trần 200 và khử trùng. Lọc trước: chỉ tin chữ (lưới khoá chữ của khâu cất, loại dòng thông báo thu hồi, entity có `mediatype` khác 0 thì bỏ — media ngoài vòng này), mỗi mã tin chỉ thử cất sớm một lần mỗi phiên. Cất mới thật thì ghi dòng riêng `kho thu hồi: đã cất 1 tin đi (cất sớm qua cửa hiển thị, khoá id:…)`. Mọi thứ khác giữ nguyên 1.4.51.

## Cập nhật 1.4.51

Bản TẮT GHI CHÚ THU HỒI + PHÁP CHỨNG TÍN HIỆU THU HỒI THẬT + SĂN KHUNG BONG BÓNG, theo hướng anh duyệt 2026-12-06 20:09 (làm mờ danh sách giữ nguyên đúng bộ code từng dòng, chặn thu hồi giữ nguyên, logic 45 cửa chặn không đổi một dòng). Log máy thật 1.4.50 (phiên 20:02:19) chốt hai lỗi của ghi chú: (1) **tín hiệu đánh dấu sai** — cửa `updateUndoWithParser:` chạy qua **mọi** tin mỗi lần nạp/đồng bộ đoạn chat (cả phiên 124 lần chặn; đúng giây mở chat có 16 lần chặn và 12 tin bị đánh dấu) nên "một lần chặn" không phân biệt được thu hồi thật, tin thường cũng bị đánh dấu; (2) **ghi chú lệch vị trí** — neo ở dải trên của `contentView` (x = 12) vì mã không có tay nắm view bong bóng, tin đi (bong bóng nằm bên phải) là sai hẳn phía. Phần **chặn + giữ nguyên bong bóng thì chạy đúng** (không tin nào bị mất) và được giữ nguyên ở bản này.

Ba phần việc: (a) **Tắt ghi chú** — gỡ lời gọi đánh dấu trong `ZUSNoteBlocked` (hàm trở về nguyên dạng 1.4.49, quyết định chặn không đổi một dòng), không lắp móc ghi chú nữa, lần chạy đầu của 1.4.51 **xoá sạch tập bền `recalledKept`** trong kho prefs, và gỡ bỏ toàn bộ helper đánh dấu/gắn của 1.4.50 (chỉ giữ khoá tập cho khâu xoá và chuỗi trích mã tin cho pháp chứng dùng lại). (b) **Pháp chứng tín hiệu thu hồi (chỉ ghi log)** — tại đúng điểm chặn `updateUndoWithParser:` (nơi cả item lẫn parser đều có mặt và tham số parser đã được kiểm chứng từ 1.4.24), 40 lần chặn đầu mỗi phiên in dấu vân tay: lớp item, mã tin (đúng chuỗi trích của khâu cất kho), lớp parser và giá trị các trường ứng viên (tên chứa undo/recall/revoke/delete/state/status/type/action/msgType) đọc phòng thủ từ cả item lẫn parser; kèm rà soát một lần mỗi phiên mọi hàm chứa recall/undo/revoke trên các lớp dữ liệu chat đã biết (bảng trắng) — chỉ ghi log, không lắp móc lên cửa nào. Đối chiếu một lần thu hồi thật (có ghi giờ) với các lần nạp thường sẽ lộ trường phân biệt cho vòng gắn ghi chú trở lại. (c) **Săn khung bong bóng (chỉ ghi log)** — móc hiển thị ô chat `ALChatTableItemCell.displayTalkTableItem:shouldRetryDownload:` giữ nguyên mẫu kiểm chữ ký `"@B"` của 1.4.50 nhưng thân móc chỉ gọi gốc rồi dump cây con (lớp + khung + bo góc, sâu ≤ 6, tối đa 120 dòng) của 3 ô đầu mỗi phiên, để vòng sau neo ghi chú theo khung bong bóng thật tìm được.

## Cập nhật 1.4.50

Bản CHỐNG THU HỒI GẮN GHI CHÚ + SỬA TRỄ NHỊP PHỤC VỤ MENU, theo phương án anh chốt 2026-12-06 19:43–19:46 (làm mờ danh sách của 1.4.49, sửa văng kho thu hồi của 1.4.47, gửi đếm ngược đã chạy thật ở 1.4.43 và bản sửa chữ của Anonymous giữ nguyên từng dòng; logic 45 cửa chặn — các quyết định chặn — không đổi một dòng, bản này chỉ THÊM một lời gọi đánh dấu tại điểm chặn thu hồi). Hai phần việc:

1. **Chống thu hồi: chặn + giữ nguyên + gắn ghi chú nghiêng.** Anh gợi ý "lưu hết tin đến, ai thu hồi thì đẩy tin đã lưu trở lại kèm dòng ghi chú" — bản này đạt đúng hình ảnh đó bằng đường chắc hơn: cửa thu hồi vốn đã bị chặn nên model của tin **không bao giờ bị xoá**, bong bóng gốc ở nguyên vị trí với nội dung thật, không cần chế tin giả (tin giả phải giả cả model/thứ tự/định danh, sẽ biến mất hoặc nhân đôi khi đoạn chat nạp lại). Mới ở bản này là khâu **đánh dấu + ghi chú**: ngay tại điểm chặn (`ZUSNoteBlocked`, nhánh thu hồi, cùng cổng `TableItem` với khâu cất kho), mã tin được bóc bằng **đúng chuỗi trích của khâu cất kho** (khoá `idKeys` trên item → `messageId` của entity → `ZUSVaultEntityID` — chính là phần sau `id:` của khoá kho) và ghi vào tập bền **`recalledKept`** trong kho prefs chung: tối đa **500 mã gần nhất (FIFO)**, mọi đọc–sửa–ghi chạy qua **hàng đợi nối tiếp của kho** (kỷ luật 1.4.47, vì điểm chặn chạy trên nhiều luồng phụ), bản sao trong bộ nhớ đọc bằng `@synchronized`. Khâu hiển thị: móc `ALChatTableItemCell.displayTalkTableItem:shouldRetryDownload:` — đúng cửa lớp viết-lại đã dùng, **kiểm chữ ký** (4 tham số, `"@B"`) trước khi gắn — gọi gốc nguyên vẹn rồi gắn nhãn **nghiêng, xám, "Tin nhắn đã bị thu hồi"** (tag `0x5A554250`) cho ô có mã đã đánh dấu; ô tái dùng cho tin chưa đánh dấu thì gỡ nhãn sót. Mã hiện có **không có tay nắm view bong bóng** của ô chat nên ghi chú neo ở **dải trên của `contentView`** của ô (x = 12, cao 13) — neo này được ghi log ở lần gắn đầu tiên của phiên. Cửa chặn nào không bóc được mã tin thì bỏ qua đánh dấu (tin vẫn giữ nguyên nhờ cửa chặn như cũ, chỉ không mang ghi chú) và có log thưa đếm được. Dấu **không tự xoá** ở bản này.
2. **Sửa trễ nhịp phục vụ menu.** Log 1.4.49 (phiên 19:31): nhịp phục vụ đầu **+0,35 giây** chạy khi cửa sổ menu còn chưa dựng (`chưa thấy cửa sổ menu (_ZDSMenuContainerWindow)`) nên dòng chỉ đáp ở nhịp **+0,9 giây** — mắt thường thấy trễ một nhịp. Nay bỏ lịch cố định: sau khi bắt ô, **khâu canh thăm 0,1 giây** chạy tối đa **1,5 giây**; mỗi nhịp chỉ kiểm tra tồn tại lặng (cửa sổ menu + hộp popup đã hiện và không mờ — đúng ngưỡng sẵn sàng của chính hàm gắn dòng) và **gắn dòng ngay** khi popup vừa hiện bằng đúng hàm gắn cũ. Hết 1,5 giây mà cửa sổ không hề hiện thì chạy **một lần** hàm phục vụ cũ với bộ đếm nhịp ép lên 1 — thử nốt tầng 1 lần cuối rồi sang tầng 2 (nút nổi) đúng khuôn cũ. Chốt thế hệ ấn giữ và **đồng hồ canh tự gỡ 0,25 giây giữ nguyên không đổi**; khâu dọn phục vụ nay tắt luôn đồng hồ thăm. Dòng log phục vụ ghi kèm độ trễ thật: `phục vụ bằng: dòng trong popup (sau x giây)`.

## Cập nhật 1.4.49

Bản GẮN DÒNG LÀM MỜ VÀO POPUP MẶC ĐỊNH, theo bản chốt minh hoạ anh duyệt 2026-12-06 19:14 và bằng chứng máy thật của 1.4.48 (log phiên 18:55; sửa văng kho thu hồi của 1.4.47, chọn nhãn của 1.4.47, mờ kiểu ảnh chụp + áp ăn liền của 1.4.48, gửi đếm ngược đã chạy thật ở 1.4.43 và bản sửa chữ của Anonymous giữ nguyên từng dòng; logic 45 cửa chặn không đổi một dòng). Ba phần việc:

1. **Tầng 1 — dòng trong popup mặc định.** Pháp chứng 1.4.48 đã tìm thấy menu thật: cửa sổ riêng `_ZDSMenuContainerWindow` (level 499) chứa `_ZDSMenuContainerRootView` → `ZDSPopoverContainerView` (240×306); các mục menu là nội dung **SwiftUI** bên trong `ZDSMenuHostingView` — không tồn tại dạng view con, không có hộp mục chung, không có nhãn mẫu dạng view. Vì vậy bản này gắn dòng của ZUS làm **view con cuối của chính `ZDSPopoverContainerView`**, đặt ngay dưới chiều cao gốc và **nới chiều cao hộp** thêm đúng chiều cao dòng (44; cỡ chữ theo nhãn mẫu trong hộp nếu có — thường không có nên dùng hệ thống 15), ghi lại chiều cao gốc + cờ đã nới để khâu dọn trả lại. Hai nhịp phục vụ +0,35/+0,9 giây đều thử tầng 1 trước; log ghi khung popup trước/sau khi gắn và một dòng **kiểm lại sống còn ở +0,5 giây** (dòng còn trong cây không, chiều cao nới còn giữ không — chỉ ghi log). Chạm dòng: ghi chỉ định theo đúng đường bảng (`ZUSListWriteDesignation`), áp lại ngay, đóng menu bằng cách **bắn target của cử chỉ chạm trên `_ZDSMenuContainerRootView`** (đọc bằng đường bóc targets sẵn có; hụt thì ẩn thẳng cửa sổ menu), kèm khâu đóng overlay sẵn có của 1.4.48 lên cửa sổ chính.
2. **Tầng 2 — nút nổi dự phòng phía trên popup.** Cả hai nhịp đều hụt tầng 1 thì hiện nút nổi sẵn có (thẻ kính mờ tối, tag `0x5A55424E`) **trong cửa sổ menu**, đặt **phía trên popup** (`y = đỉnh popup − 54`, x/rộng theo popup, đưa lên trước nhất trong view gốc menu) — không còn bị popup che như hồi nút ở cửa sổ chính. Cửa sổ menu cũng không có thì ngã về khuôn 1.4.48 trong cửa sổ chính (trên/dưới thẻ ảnh chụp dòng). Mỗi lượt ấn giữ chỉ **một** trong hai tầng hiện; log ghi rõ `phục vụ bằng: dòng trong popup` / `phục vụ bằng: nút nổi phía trên popup`.
3. **Đồng hồ canh viết lại + pháp chứng tỉa.** Bản 1.4.48 canh "ZDSOverlay còn trong cửa sổ chính" mà overlay đó thường trú → số lần tự gỡ trên máy thật là **0**, nút sống mãi sang cả màn chat. Nay đồng hồ 0,25 giây canh **cửa sổ menu đã bắt** (weak): cửa sổ mất/ẩn/`alpha < 0.05` thì gỡ, kèm **chốt cuộn** (contentOffset.y của danh sách lệch mốc lúc phục vụ quá 2pt thì gỡ) và chốt thế hệ ấn giữ như cũ. Gỡ = bỏ dòng (trả chiều cao hộp nếu đã nới và hộp còn) + bỏ nút nổi + tắt đồng hồ, log ghi lý do (`menu đã đóng` / `đã cuộn danh sách` / `lượt ấn giữ mới thay thế`). Pháp chứng tỉa: bỏ dump +2,5 giây và bỏ dump cây CALayer của ZDSOverlay (đúng 1 layer — đường chết), giữ dump mọi cửa sổ ở +1,5 giây.

## Cập nhật 1.4.48

Bản NÚT NỔI làm mờ + mờ kiểu ảnh chụp + áp mờ ăn liền, theo bằng chứng máy thật của 1.4.47 (log phiên 18:22; sửa văng kho thu hồi của 1.4.47, gửi đếm ngược đã chạy thật ở 1.4.43 và bản sửa chữ của Anonymous giữ nguyên từng dòng; logic 45 cửa chặn không đổi một dòng). Bốn phần việc:

1. **Nút nổi thay khâu chèn menu.** Log 1.4.47 chốt: `ZDSOverlay` là view **rỗng** (dump cây con = đúng 1 view là chính nó), thẻ ảnh chụp dòng (`UIImageView` 366×72) là view con **trực tiếp của cửa sổ** đứng cạnh overlay, và khâu chấm điểm hộp chứa kết "không ứng viên nào" — menu thật của Zalo không nằm trong cây view của cửa sổ chính ở các mốc đã dump, nên khâu chèn mục vào menu (1.4.46/1.4.47) là đường chết. Bản này **xoá hẳn khâu chèn** (hàm chèn + chấm điểm hộp chứa + các hàm phụ chỉ nó dùng) và thay bằng **nút nổi**: khâu bắt ô giữ nguyên (leo từ view của cử chỉ ấn giữ lên ô, phân giải `cachedItem` → `threadid`), hẹn +0,35/+0,9 giây hiện một thẻ kính mờ tối bo tròn (tag `0x5A55424E`, cao 44, rộng và x theo thẻ ảnh; thẻ gần đáy màn hình thì nút nhảy lên trên thẻ) ngay dưới thẻ ảnh chụp dòng, chữ **"Làm mờ tin nhắn này"** / **"Bỏ làm mờ tin nhắn này"** theo trạng thái chỉ định hiện tại. Chạm nút: ghi chỉ định theo đúng đường bảng (bước ghi tách thành `ZUSListWriteDesignation` dùng chung với tay chạm cũ), áp lại ngay, đóng menu bằng khâu đóng sẵn có, gỡ nút. Một đồng hồ canh 0,35 giây tự gỡ nút khi menu đóng (`ZDSOverlay` biến mất) hoặc có lượt ấn giữ mới (thế hệ ấn giữ tăng ở mỗi lần bắt ô). Nút chỉ hiện qua đúng đường bắt ô có `threadid` này, không hiện ở bất kỳ đâu khác.
2. **Mờ kiểu ảnh chụp.** Dạng cũ là một miếng `UIVisualEffectView` cứng 296×20,7 dán trong nhãn — to hơn dòng chữ, nhìn "kỳ" như anh nhận xét. Nay: **chụp chính dòng chữ** của nhãn xem trước thành ảnh (vẽ layer của nhãn ở tỉ lệ màn hình), làm mờ gaussian bán kính ≈7 qua CoreImage (các lớp `CI*` tra động bằng `NSClassFromString` vì Makefile không link CoreImage; kẹp mép bằng `CIAffineClamp`; một `CIContext` dùng chung), đặt ảnh trong `UIImageView` **ngay trên nhãn**, đúng khung của nhãn trong superview, và **ẩn nhãn thật** — nhìn như chính chữ bị mờ, mép mềm tự nhiên. Vẫn cùng tag `0x5A55424C` nên khâu kiểm lại +0,5 giây và hai nhịp gia cố giữ nguyên; gia cố cho dạng ảnh bám khung hiện tại của nhãn và **chỉ chụp lại khi cỡ bounds hoặc chữ của nhãn đổi** (ô tái dùng cho đoạn khác tự chụp đúng chữ mới). Gỡ mờ đi qua một hàm gỡ chung (gỡ view mờ + trả nhãn về hiện) ở cả ba nhánh gỡ. Chuỗi chụp/lọc hỏng ở mắt nào thì **ngã về dạng kính cũ** giữ nguyên làm dự phòng; dòng log PHỦ MỜ ghi kèm `kiểu=ảnh mờ` / `kiểu=kính (dự phòng)`. Khâu chọn nhãn của 1.4.47 (vùng phụ đề `_subtitleView`/`_middleBottom` trước, dự phòng hình học sau) không đổi.
3. **Áp mờ ăn liền.** Bản cũ ghi chỉ định xong phải chờ ô xếp lại bố cục/cuộn mới thấy mờ. Nay mọi điểm ghi chỉ định — tay chạm nút nổi và công tắc "Làm mờ đoạn này" trong bảng ZUS (gọi tại đúng điểm ghi của nhánh `perbool`) — đều hẹn **áp lại ở +0,05 giây** lên mọi ô đang hiện của `UICollectionView` danh sách (hàm `ZUSListScheduleVisibleReapply`). Kèm móc `viewWillAppear:` của `InboxViewController` (kiểm mã hoá `v20@0:8B16` trước khi gắn đúng bài học #54, gọi orig nguyên vẹn): quay lại tab Tin nhắn là áp lại ngay, và chỉ áp khi ít nhất một trong hai kho chỉ định (sổ uid / cờ `blurchat` trong kho perChat) không rỗng.
4. **Pháp chứng nền (chỉ ghi log).** Ở +1,5/+2,5 giây sau mỗi lần bắt ô ấn giữ: dump **mọi cửa sổ của mọi scene** đang nối (lớp, `windowLevel`, khung, cây con sâu tối đa 6, tối đa 250 view mỗi cửa sổ; cửa sổ không phải `ZARootWindow` đánh dấu `>>>`) và **cây CALayer của `ZDSOverlay`** (tên lớp + khung, sâu tối đa 6, tối đa 200 lớp) — tiếp tục săn menu thật của Zalo cho vòng sau nếu cần. Thuần ghi log, không đổi hành vi.

## Cập nhật 1.4.47

Bản SỬA VĂNG + sửa hai điểm chết của làm mờ danh sách, theo bằng chứng máy thật của 1.4.46 (log phiên 17:52 + file .ips anh gửi; gửi đếm ngược đã chạy thật ở 1.4.43 và bản sửa chữ của Anonymous giữ nguyên từng dòng; logic 45 cửa chặn không đổi một dòng). Ba phần việc:

1. **Sửa văng — đồng bộ luồng kho thu hồi.** File .ips `Zalo-2026-12-06-175420.ips`: văng lúc 17:54:18, `EXC_BAD_ACCESS` tại 0x78 trên luồng phụ xử lý loạt tin (`dispatch_apply`), ngăn xếp Zalo → `ZUS.dylib` → `setObject:forKeyedSubscript:`; log cùng giây là cụm "kho thu hồi: đã cất 1 tin" dồn dập xen các dòng chặn thu hồi. Nguyên nhân: các cửa thu hồi chạy **song song trên nhiều luồng phụ** mà kho không có khoá nào — từ điển parser đi cùng (`gVaultParsers`) bị ghi đồng thời, vòng đọc–sửa–ghi kho trong prefs cũng đua nhau. Nay **mọi lần chạm vào kho** (cất parser, lấy parser, cất tin — toàn thân hàm cất) chạy nối tiếp qua **một hàng đợi riêng của kho** (hàng đợi serial + khoá specific để lời gọi lồng nhau chạy thẳng, không kẹt); lần dùng kho đầu tiên ghi log "kho thu hồi: đồng bộ luồng đã bật". Rà cùng họ trên đường xử lý tin: sổ mã media của lớp viết-lại nạp bằng `dispatch_once` (bản cũ tạo tập không khoá), sổ mã đã xử lý của lớp viết-lại nay qua một khoá `@synchronized` riêng; các sổ đã có khoá sẵn giữ nguyên; bản đồ tên kho chỉ được gọi từ màn hình kho trên luồng giao diện nên để nguyên. **Hành vi cất giữ nguyên**: cùng khoá, cùng nội dung, cùng giới hạn 200, cùng các dòng log — chỉ thêm tính nối tiếp. Đây cũng là nghi phạm chính của vụ "mới mở app có lúc sập" (mở app = Zalo đồng bộ loạt tin = đúng cửa sổ đua này).
2. **Nhắm đúng nhãn xem trước.** Log 1.4.46: dòng áp mờ ghi khung `{{342, 21}, {32, 14}}` — lớp mờ sống khoẻ nhưng đáp lên **nhãn giờ** ở mép phải dòng, vì vòng chọn cũ lấy "nhãn còn lại có chữ dài nhất" mà nhãn xem trước thật không thắng nổi (chữ của nó có thể nằm ở `attributedText`). Nay chọn theo cấu trúc: **trước tiên** tìm trong vùng phụ đề của `InboxListItem` (biến `_subtitleView`, hụt thì `_middleBottom` — đọc ivar phòng thủ có kiểm mã hoá), lấy nhãn rộng nhất trong vùng đó; **dự phòng hình học**: nhãn rộng nhất có bề rộng ≥ 120 ở nửa dưới của ô, loại nhãn bắt đầu trong vùng đuôi (x ≥ bề ngang ô − 70 — chỗ nhãn giờ đứng). Dòng log PHỦ MỜ nay kèm **12 ký tự đầu + lớp của nhãn đích** để đối chiếu. Cơ chế lớp mờ (tag, khung nới, hai nhịp gia cố, quyết định) giữ nguyên.
3. **Bắt ô menu qua cử chỉ ấn giữ.** Log 1.4.46: móc `_handleMenuGesture:` gắn đủ cả ba lớp ô mà **không nổ lần nào** (cửa chết); đường quan sát viên nổ thật nhưng không mang theo ngữ cảnh ô. Nay tại điểm nổ của quan sát viên: leo từ **view của chính cử chỉ** lên ô chứa nó (một trong ba lớp ô), phân giải `cachedItem` → `threadid`/`uid`/nhóm, điền đúng các biến ngữ cảnh hàm chèn đọc, hẹn chèn +0,35/+0,9 giây như cũ — và khâu bắt chạy ở **mọi lần ấn giữ** (bản cũ bị cổng "dump một lần/phiên" chặn từ lần ấn thứ hai). Ba thân móc `_handleMenuGesture:` bỏ khâu bắt ô, chỉ còn ghi log. Đường phân giải theo vị trí thẻ ảnh giữ làm dự phòng cuối; các dòng log chèn nay ghi đủ số trung gian: khung thẻ, phần giao tốt nhất (%), `threadid` đã bắt.

## Cập nhật 1.4.46

Bản LÀM THẬT tính năng làm mờ danh sách (anh dặn 2026-12-06 "làm luôn đi để a test 1 lần" — làm thật để test một lần thay vì cài bản pháp chứng 1.4.45 trước; gửi đếm ngược đã chạy thật ở 1.4.43 và bản sửa chữ của Anonymous giữ nguyên từng dòng). Thiết kế chốt 2026-12-04, anh nhắc lại nguyên văn 16:59: ở bảng tin bên ngoài, **ấn giữ** một người/group → bảng như bình thường **thêm một dòng "Làm mờ tin nhắn này"**, chọn là **áp dụng liền**; muốn mở thì ấn giữ lại, dòng đó hiện **"Bỏ làm mờ tin nhắn này"**, chọn là hết mờ liền; **chỉ dòng chữ xem trước mờ**, tên/ảnh/giờ giữ nguyên, chạm vào dòng vẫn mở đoạn chat như thường. Hai phần việc:

1. **Chèn mục menu (A)** — thân móc `_handleMenuGesture:` của 1.4.45 (giữ nguyên: kiểm khuôn `v@:@`, gọi orig, ghi log) gọi thêm khâu **bắt ô**: giữ ô (weak) + `threadid`/`uid`/nhóm qua đường `cachedItem`, hẹn chèn ở **+0,35 và +0,9 giây**; đường quan sát viên ấn giữ 1.4.44 cũng hẹn chèn cùng hàm làm **dự phòng** — đường đó không bắt được ô thì hàm chèn tự **phân giải đoạn theo vị trí** (ô danh sách nào trong cửa sổ giao nhiều nhất với thẻ ảnh chụp dòng trong `ZDSOverlay`, nhận khi phần giao ≥ 25% diện tích thẻ). Hàm chèn: tìm `ZDSOverlay` (bản thêm sau cùng ở tầng 1 của cửa sổ), thu trọn cây con, xác định **thẻ ảnh chụp dòng** (`UIImageView` rộng ≥ 300, cao 40..130) để loại cây con của nó, rồi **chấm điểm hộp chứa**: view có ≥ 2 view con "giống mục" (`UIControl` / có cử chỉ chạm / chứa `UILabel` chữ ngắn 1..40 ký tự), cộng điểm khi các mục con xếp cột đều nhau; thắng = điểm cao nhất (sâu hơn thắng khi bằng điểm, nhỏ hơn thắng tiếp). Gắn **dòng của ZUS** (`UIView`, tag `0x5A55424D`) xuống cuối hộp chứa: khung theo mục mẫu (x/rộng/cao của mục con đầu tiên cao ≥ 30, hụt thì cao 44), nhãn theo cỡ chữ + màu chữ + lề trái của nhãn mẫu (hụt thì 16/16), chữ theo trạng thái chỉ định hiện tại của đoạn (đọc bằng đúng các đầu vào khâu áp mờ tra). **Nới chiều cao hộp chứa** khi dòng vượt đáy hộp, và **nới thêm thẻ nền** khi xác định được đúng một thẻ tổ tiên có màu nền ôm hộp chứa (mơ hồ thì không nới thẻ — dòng chồng lên vẫn hơn vỡ bố cục). Tìm không ra hộp chứa thì ghi tóm tắt điểm các ứng viên và **để nguyên menu gốc**; bản dump `ZDSOverlay` +1,2 giây của 1.4.45 giữ nguyên làm bản đồ dự phòng. **Chạm dòng của ZUS**: ghi chỉ định theo **đúng đường bảng ZUS** — cờ `blurchat` trong kho `perChat` theo `threadid` (bật ghi `@YES`, tắt xoá khoá; ghi kho + rung chuông Darwin + nạp lại cài đặt), đoạn 1-1 có `uid` thì gương thêm sổ uid bằng đúng nhánh 1-1 của `ZUSListMenuSetDesignated`; rồi **áp/gỡ mờ ngay** (leo từ ô đã bắt lên `UICollectionView`, chạy thân áp lên mọi ô đang hiện; hụt thì ngã về `ZUSListMenuRefreshVisible`); rồi **đóng menu** — ưu tiên bắn target/action của cử chỉ chạm gắn trên chính `ZDSOverlay` hoặc view con nền phủ ≥ 90% overlay (đọc bằng đường bóc targets của 1.4.44), không đọc được thì gỡ thẳng `ZDSOverlay` khỏi cửa sổ; cuối cùng dọn ngữ cảnh đã bắt.
2. **Gia cố khâu vẽ (B)** — khâu áp và quyết định mờ **giữ nguyên từng dòng**; chỉ thêm **hai nhịp gia cố ở +0,1 và +0,5 giây** sau mỗi lần áp (đường áp **thêm** lẫn đường áp **giữ** — điểm trả về sớm khi lớp mờ đã tồn tại nay hẹn gia cố trước khi trả về, quyết định không đổi): bám ô + nhãn đã bắt ở điểm áp (weak), đọc lại bounds **hiện tại** của nhãn, đặt lại khung lớp mờ = `CGRectInset(bounds, -4, -2)`, đưa lớp mờ lên **trước nhất** trong các view con của nhãn; ghi log khung nhãn hiện tại + khung lớp mờ + giá trị `clipsToBounds` của nhãn (chỉ ghi, không đổi). Log khâu vẽ + kiểm lại +0,5 giây của 1.4.45 giữ nguyên.

Toàn bộ pháp chứng 1.4.44 + 1.4.45 (tay cầm, dump cửa sổ, dump ZDSOverlay, quyết định từng ô, móc log `_handleMenuGesture:`) giữ nguyên làm bằng chứng dự phòng cho vòng này.

## Cập nhật 1.4.45

Bản PHÁP CHỨNG vòng 2 cho làm mờ danh sách — vẫn chỉ thêm ghi nhật ký và quan sát, **không thay đổi hành vi nào** (anh chốt gói 2026-12-06; gửi đếm ngược đã chạy thật ở 1.4.43 và bản sửa chữ của Anonymous giữ nguyên từng dòng). Log 1.4.44 (phiên 16:36) đã trả về đủ ba đáp án: **(A)** tay cầm mở menu chính là method `_handleMenuGesture:` của **chính lớp ô** (cử chỉ `_menuGesture` của cả ba lớp ô đều trỏ về chính ô; hai cử chỉ của `InboxListItem` chỉ là máy vuốt); **(B)** menu tuỳ biến là **`ZDSOverlay`** — lớp phủ toàn màn hình mọc ở tầng trên cùng của `ZARootWindow` sau ấn giữ, bên trong có thẻ ảnh chụp dòng vừa ấn (366×72 ở y≈553) — nhưng các **mục menu thật chưa chụp được** (dump cửa sổ vòng trước chỉ sâu 4 tầng, chụp ở +0,8 giây); **(C)** quyết định mờ của đoạn Hạnh (`213497080`) đọc **"sẽ phủ mờ"** (chỉ định có trong kho `blurchat`, công tắc tổng bật) — logic đúng tới quyết định, điểm chết nằm **trong khâu vẽ**. Bản này gắn ba máy ghi vòng 2:

1. **Móc log-only `_handleMenuGesture:`** — tại điểm lắp móc layout của danh sách: đọc mã hoá của method ở cả ba lớp ô và ghi log; **chỉ gắn móc khi mã hoá đúng khuôn một tham số object** (trả void, đúng 1 tham số thật là object — họ `v@:@`; khác khuôn thì chỉ ghi log, không móc lớp đó — bài học #54). Thân móc gọi orig nguyên vẹn rồi mới ghi (tối đa 4 dòng/phiên): lớp ô, trạng thái cử chỉ (đọc qua tham số sau khi kiểm `isKindOfClass` `UIGestureRecognizer`) và `threadid` của ô qua đường `cachedItem`.
2. **Dump trọn cây `ZDSOverlay`** — cùng điểm nổ của quan sát viên ấn giữ 1.4.44, hẹn thêm một bản dump ở **+1,2 giây** (bản dump cửa sổ nông ở +0,8 giây giữ nguyên): tìm `ZDSOverlay` trong các view tầng 1 của cửa sổ chứa danh sách (lớp tra một lần bằng `NSClassFromString`, lấy bản thêm **sau cùng**; không thấy thì ghi rõ) rồi dump **toàn bộ cây con** — không giới hạn độ sâu, tối đa 300 view, ngăn xếp tường minh, thu vào mảng giữ tham chiếu trước rồi mới ghi, cùng khuôn dump thanh nhập (thụt lề theo độ sâu, khung quy về cửa sổ, ẩn, alpha, hậu tố cử chỉ, targets/actions hỏi riêng từng sự kiện); riêng lá `UILabel`/`UIButtonLabel` kèm chữ đang hiện (khi ngắn) để đọc được tên các mục menu.
3. **Log khâu vẽ** — ngay tại điểm áp mờ thật, sau khi lớp mờ được gắn vào nhãn xem trước: mỗi `threadid` một lần, tối đa 6 dòng/phiên — view đích (lớp, khung trong ô, khung trong cửa sổ) và lớp mờ thật (superview, khung, hiệu ứng); kèm một lần kiểm lại ở **+0,5 giây** trên hàng chờ chính: lớp mờ còn nằm trong cây của ô không (tra bằng đúng tag `0x5A55424C` mà khâu áp dùng), khung và superview lúc đó — chốt lớp mờ chết ở đâu: không được gắn, gắn sai khung, hay bị gỡ sau khi gắn.

Có ba máy ghi này, bản sau mới chèn mục "Làm mờ dòng này" vào đúng cấu trúc menu ZDS và sửa đúng điểm chết của khâu vẽ.

## Cập nhật 1.4.44

Bản PHÁP CHỨNG cho làm mờ danh sách — chỉ thêm ghi nhật ký và quan sát, **không thay đổi hành vi nào** (anh chốt gói 2026-12-06; gửi đếm ngược đã chạy thật ở 1.4.43 và bản sửa chữ của Anonymous giữ nguyên từng dòng). Log test 1.4.43 (phiên 15:55) cho thấy phía danh sách đã đủ hết mà vẫn **0 lớp mờ**: mô hình lấy được qua `cachedItem` (cả `threadid` lẫn `uid`), móc `layoutSubviews` đã gắn lên cả ba lớp ô, đoạn của Hạnh (`213497080`) đã chỉ định mờ qua bảng — nhưng chưa một lớp mờ nào được vẽ. Và menu ấn giữ dòng **không đi qua hai cửa đã dò**: `presentViewController` trên `InboxViewController` + `showChatLabelSettingActionSheetWithLog:` gắn đủ mà **0 lần nổ** qua mọi phiên; VC danh sách cũng không khai menu ngữ cảnh UIKit. Ấn giữ dòng chạy qua cử chỉ + block riêng của chính `InboxListItem` (`_zdsLongPressedGesture` → `_onLongPressedActionHandler`) và menu là view tuỳ biến. Bản này gắn ba máy ghi:

1. **Tay cầm** — ngay trong luồng xếp bố cục của ô, mỗi lớp ô một lần mỗi phiên: đọc cử chỉ `_menuGesture` của ô và `_zdsLongPressedGesture` + `_zdsPressedGesture` của `InboxListItem`, ghi từng cặp target/action của chúng (đọc mảng `targets` trong `@try`, bóc target/action khỏi đối tượng bọc một cách phòng thủ) — chỉ mặt đối tượng + selector mở menu; đọc không được cũng ghi rõ thay vì im lặng.
2. **Dump cửa sổ sau ấn giữ** — gắn handler dùng chung của ZUS làm target **quan sát thuần** vào chính `_zdsLongPressedGesture` của item (khử trùng hai lớp: soi targets sẵn có của cử chỉ + sổ đã gắn; quan sát viên không bao giờ huỷ/sửa cử chỉ). Khi một lần ấn giữ dòng bắt đầu, hẹn đúng **một** bản dump sau 0,8 giây trên hàng chờ chính: cây con của cửa sổ chứa danh sách, sâu tối đa 4 tầng, tối đa 200 view, cùng khuôn dump của đếm ngược. Nền chụp ở lần xếp bố cục đầu phiên (lớp các view tầng 1 của cửa sổ); nhánh tầng 1 nào có lớp **không** nằm trong nền thì mọi dòng của nhánh mang tiền tố `>>>` — menu tuỳ biến sẽ tự sáng lên.
3. **Quyết định từng ô** — ngay tại điểm quyết định mờ trong móc layout: mỗi `threadid` một lần, tối đa 12 dòng/phiên, ghi **đúng các đầu vào quyết định thật sự tra** (threadid có trong kho `blurchat` theo đoạn không, uid có trong sổ uid không, công tắc mờ tổng) kèm kết luận ("sẽ phủ mờ" / "không chỉ định" / "thiếu uid lẫn threadid") — chốt điểm gãy giữa chỉ định và khâu vẽ. Có ba máy ghi này, bản sau mới chèn mục menu + sửa khâu vẽ một lần cho trúng.

## Cập nhật 1.4.43

Nối bộ tìm đếm ngược vào nút gửi thật + chốt chặn trước khi bấm hết giờ (anh chốt gói 2026-12-06 sau khi duyệt mẫu vị trí nút; điều kiện kèm theo vẫn giữ: **bản sửa chữ của Anonymous giữ nguyên** — vòng này chỉ đụng tính năng gửi đếm ngược). Dump riêng thanh nhập của 1.4.42 (phiên 14:58) đã chốt dứt điểm: thanh `KBToolbarView` **không có nút gửi riêng** — mọi nút dùng chung lớp `PromoteButton` và chung action `KBToolbarView -> toolbarDidPress:` (Zalo phân biệt nút bằng chính nút được bấm). Lúc có chữ, nút `PromoteButton` hiện hình ở rìa phải nhất (`{{336,431},{48,48}}`, alpha 1.00, icon 28×26) chính là nút mà icon của nó biến thành mũi tên gửi. Bản đếm `TypoButton` toàn cửa sổ: **đúng một bản**, nằm mép trái `{{0,431},{48,48}}`, **alpha 0.00 vĩnh viễn** — thành viên tàng hình, không bao giờ là nút gửi. Bộ tìm cũ loại `PromoteButton` (luật từ 1.4.31) nên lúc có chữ không còn ứng viên đặt được nào, phải ngã về `TypoButton` rồi bị cổng đặt nút phủ chặn — nút phủ không bao giờ đặt được ở đoạn chat chính. Bản này:

1. **Nút gửi lúc có chữ = nút hiện hình phải nhất** — lõi đặt phủ hỏi trước hàm mới `ZUSFindSendButtonRightmostPlaceableIn`: chỉ loại `PickerQualityButton`, `PromoteButton` **được dự tuyển**; thắng là ứng viên **đặt được** (không ẩn, alpha ≥ 0.05, đã vào cửa sổ — đúng chuẩn 1.4.42) có **tâm-x trong cửa sổ lớn nhất**. Không có ứng viên đặt được thì ngã về bộ tìm cũ nguyên vẹn; đường mở đoạn (ô trống) giữ đúng hành vi cũ. Dòng "nút gửi được chọn" của đường này ghi hậu tố "(nút hiện hình phải nhất lúc có chữ)" kèm khung trong cửa sổ của nút thắng.
2. **Chốt chặn trước khi bấm hết giờ** — trong `ZUSCountdownExpire`, ngay sau bước trả chữ về ô nhập và trước nhịp bấm gửi thật: kiểm lại nút gửi thật còn đặt được (không ẩn, alpha ≥ 0.05, còn trong cửa sổ) **và** ô nhập hiện còn chữ. Trượt một trong hai thì **không bấm** — chữ để nguyên trong ô nhập cho anh tự xử lý, phần dọn dẹp kết thúc như một lần huỷ (kho giữ đã xoá, số trên nút phủ đã dọn), kèm dòng log "hết giờ nhưng nút gửi không còn hợp lệ — giữ tin trong ô nhập, không bấm". Luật nhận ô (phải qua `KBChatInputComponentView`), cổng chặn đặt phủ, máy đếm/giữ/huỷ/khôi phục và bản sửa chữ của Anonymous giữ nguyên từng dòng.

## Cập nhật 1.4.42

Lọc hiện hình cho bộ tìm nút gửi đếm ngược + dump riêng thanh nhập (anh chốt gói 2026-12-06, kèm điều kiện: **bản sửa chữ của Anonymous giữ nguyên** — vòng này chỉ đụng bộ tìm nút gửi và chẩn đoán đếm ngược). Pháp chứng của 1.4.41 (phiên 14:37) đã chốt term chặn khâu đặt nút phủ: nút `TypoButton` được chọn có **alpha=0.00, chưa vào cửa sổ nào, khung nằm ở gốc toạ độ {{0,0},{48,48}}** — nó là **bản ma** (bản mẫu/rời), cổng chặn nó là đúng, lỗi nằm ở khâu chọn vớ phải bản ma. Dump lúc mở đoạn cũng chốt thanh nhập khi trống chỉ có `HPGrowingTextView` + `TypoButton` + `PromoteButton` ×4 — không có nút gửi riêng. Nhưng dump toàn cụm lúc có chữ **không chạm được `KBToolbarView`** (giới hạn 220 view bị `KBContentView` + các ô chọn ảnh ăn hết) và tên action in trống vì hỏi gộp `UIControlEventAllEvents`. Bản này:

1. **Bộ tìm nút gửi có chuẩn "đặt được"** — ứng viên chỉ tính khi không ẩn, alpha ≥ 0.05 **và đã vào cửa sổ** (đúng ba term mà cổng chặn của khâu đặt phủ vẫn đòi). Ưu tiên ứng viên đặt được ở rìa phải nhất; không có ứng viên đặt được thì ngã về đúng lựa chọn cũ (công thức dự phòng không đổi để log còn đối chiếu được). Dòng dò nút nay in cả alpha + có cửa sổ của từng ứng viên; dòng "nút gửi được chọn" ghi rõ đường thắng: "chọn theo lọc hiện hình" hoặc "chọn dự phòng (không ứng viên hiện hình)". Tập lớp ứng viên, hai lớp bị loại (`PromoteButton`, `PickerQualityButton`) và cổng chặn của khâu đặt phủ giữ nguyên.
2. **Dump riêng thanh nhập + đếm TypoButton** — mỗi phiên một lần ở lần có chữ đầu tiên, ngay trước khi đặt phủ: chỉ dump cây của `KBToolbarView` (tối đa 150 view, cùng khuôn dump cụm: thụt lề theo độ sâu, khung quy về cửa sổ, ẩn, alpha, bộ nhận diện cử chỉ) nhưng in targets/actions **hỏi riêng từng sự kiện** (chạm nhả / chạm xuống / đổi trị) — cách hỏi mà dòng "nút gửi được chọn" đã chứng minh in đúng tên selector trên máy. Kèm **đếm mọi `TypoButton` trong cửa sổ** của ô nhập: tổng số + khung/ẩn/alpha của từng bản (tối đa 6) — chốt dứt điểm có TypoButton thật nào đang sống ngoài bản ma hay không. Hai bản dump toàn cụm của 1.4.41 giữ nguyên.

## Cập nhật 1.4.41

Bản PHÁP CHỨNG cho tính năng gửi đếm ngược — chỉ thêm ghi nhật ký, **không thay đổi hành vi nào** (anh chốt gói 2026-12-06). Log test 1.4.40 (phiên duy nhất 14:12) cho thấy luật nhận ô của 1.4.40 chạy đúng: ô nhập chính được nhận (chuỗi tổ tiên qua `KBChatInputComponentView` như kỳ vọng), ô soạn của màn sửa Anonymous bị loại đúng lý do. Nhưng mọi lần đặt nút phủ ở đoạn chat chính vẫn chết ở cổng kiểm tra hiện của nút được chọn (`TypoButton`) — dòng log cũ chỉ nói "chưa hiện" mà không nói term nào chặn (ẩn / alpha dưới 0,05 / chưa vào cửa sổ). Và một nghi vấn lớn hơn vẫn treo: qua mọi vòng dò, kho nút `UIButton` trong thanh chỉ có `PromoteButton` ×4, `TypoButton` và `PickerQualityButton` thoáng qua — **không nút nào đổi hiện/ẩn theo việc ô có chữ**, trong khi nút gửi thật của Zalo phải hiện khi có chữ; nút gửi thật có thể là một `UIControl` khác hoặc một view bắt cử chỉ nằm ở chỗ khác trong cụm nhập. Bản này soi cả hai:

1. **Pháp chứng cổng chặn đặt phủ** — dòng log ở cổng kiểm tra hiện của khâu đặt phủ nay ghi rõ term nào trượt kèm trị số của nút bị chọn: lớp, ẩn, alpha, có cửa sổ hay chưa, và khung quy về cửa sổ ("nút bị cổng chặn").
2. **Dump toàn cây cụm nhập** — mỗi phiên dump hai lần toàn bộ cây view của cụm `KBChatInputComponentView`: một lần ở trạng thái mở đoạn (sau lần đặt phủ của đường hiện màn) và một lần ở trạng thái có chữ (ngay trước lần đặt phủ đầu tiên). Mỗi view một dòng: lớp, khung quy về cửa sổ, ẩn, alpha; `UIControl` kèm targets/actions của mọi sự kiện; view có bộ nhận diện cử chỉ kèm lớp của chúng; dòng nào có tên lớp hoặc action chứa "send" (không phân biệt hoa thường) được đánh dấu `>>>`. Bản sau mới chốt nút gửi thật theo bằng chứng dump này.

## Cập nhật 1.4.40

Hai sửa từ log test 1.4.39 (2 phiên 13:23 + 13:24; anh chốt gói 2026-12-06) — cả hai đều ở tính năng gửi đếm ngược, sửa chuyện nó bám nhầm màn:

1. **Đếm ngược — chỉ nhận ô qua cụm nhập chat thật** — luật không neo của 1.4.39 nhận đúng ô nhập chính (chuỗi tổ tiên qua `KBChatInputComponentView` > `KBToolbarView` > `HPGrowingTextView` > `MyTextView` > `HPTextViewInternal`) nhưng nhận nhầm cả ô soạn của màn sửa Anonymous: ô `UITextView` thường đó có chuỗi tổ tiên qua `UINavigationTransitionView` / `UIStackView`, leo lên gặp khung chứa nút điều hướng `_UIModernBarButton` nên lọt lưới — nút phủ bị đặt lên nút của màn sửa và đếm ngược chạy ngay tại đó (giữ tin, hết giờ bấm "gửi" vào nút điều hướng). Nay chính vòng leo tổ tiên của luật nhận phải chứa một view thuộc lớp `KBChatInputComponentView` (phân giải một lần bằng `NSClassFromString`, cache vào biến tĩnh; máy không có lớp này thì coi như không khớp) mới nhận ô; ô bị loại vì thiếu cụm này được ghi log tối đa 3 lần/phiên ("bỏ qua ô nhập ngoài cụm nhập chat"). Phần còn lại của luật nhận và đặt phủ giữ nguyên như 1.4.39.
2. **Bộ tìm nút gửi — loại `PickerQualityButton`** — log 1.4.39 (phiên 13:23): lúc ô có chữ, bộ tìm chọn `PickerQualityButton` (nút chọn chất lượng ảnh, targets `KBToolbarView -> toolbarDidPress:`) làm "nút gửi", rồi khâu đặt phủ kết luận nó chưa hiện → nút phủ không bao giờ đặt được ở đoạn chat chính. Nay loại lớp này khỏi vòng chọn bằng đúng cơ chế đã dùng cho `PromoteButton`; ứng viên thắng mới (kỳ vọng `TypoButton`) sẽ được dòng log "nút gửi được chọn" ghi danh ở lần test tới.

## Cập nhật 1.4.39

Hai việc từ log test 1.4.38 (phiên duy nhất 12:46, 1.201 dòng; anh chốt gói 2026-12-06):

1. **Đếm ngược — bỏ neo hẳn** — cả hai neo của 1.4.38 đều trượt trên máy: lúc gõ, bàn phím đang dựng nên thanh nhập bị nhấc lên theo bàn phím, bộ tìm thanh từ `vc.view` (kiểm tra hình học sát đáy) trả nil và ô phân giải ra trống; đồng thời cụm nhập `KBChatInputComponentView` / `KBToolbarView` là cụm bám theo bàn phím, chuỗi `superview` của ô nhập không đi qua `vc.view` nên phép "nằm trong đoạn đang mở" cũng hụt → 0 lần nhận, 0 lần đặt nút phủ. Nay nhận ô khi cổng mở + đang có đoạn chat mở + đối tượng là `UITextView` + leo tổ tiên của chính ô đó gặp khung mà cây con cho ra nút gửi (khung đó là thanh của ô). Đặt nút phủ theo cặp (thanh, ô) qua một lõi chung: gốc đặt là `superview` của thanh, ghi vào `gCDRootView`, và mọi tra/dọn nút phủ đi qua một hàm tìm chung (`vc.view` + `gCDRootView`) nên không đặt trùng, dọn không sót. Kèm log chuỗi tổ tiên của ô nhập (1 lần/phiên) và cột "nhận ô này" thay cột "khớp" trong nhật ký 6 lần bắn đầu.
2. **Mờ danh sách — đọc thẳng `threadid` từ mô hình** — 1.4.38 đã lấy được mô hình qua `cachedItem` (lớp `UXInboxMessageCellItem`) nhưng trích mã vẫn trượt: property thật tên `threadid` (thường) trong khi lưới khoá hỏi `threadId` (hoa I). Nay đọc `threadid` bằng `msgSend` có kiểm tra mã hoá (nhận cả `NSString` lẫn `NSNumber`); mô hình có `entity` thì chạy bộ trích mã entity sẵn có (`ZUSVaultEntityID`) để lấy uid đoạn 1-1. Đối chỉ định theo hai khoá riêng: `threadid` ↔ cờ `blurchat` theo đoạn, `uid` ↔ sổ uid; dòng log mỗi ô in cả `threadid` lẫn `uid`.

## Cập nhật 1.4.38

Ba việc từ log test 1.4.37 (418.354 dòng, ~34 phiên; anh chốt gói 2026-12-06):

1. **Đếm ngược — đổi luật chấp nhận ô nhập** — log 1.4.37 kết án dứt điểm: thông báo đổi chữ bắn đều, đối tượng là `HPTextViewInternal` (lớp con của `UITextView` — ô nhập của Zalo LÀ `UITextView`), cổng đều mở, nhưng đối chiếu danh tính "khớp ô nhập đoạn đang mở" = 0 ở mọi lần bắn → 0 lần đặt nút phủ, 0 lần đếm. Bộ phân giải đi từ thanh nhập trả về một ô nhập khác luôn trống. Nay bỏ so địa chỉ: đối tượng của thông báo là `UITextView` nằm trong cây view của đoạn chat đang mở (leo `superview` tới `vc.view`) thì nhận chính nó làm ô nhập (cất vào `gCDTextView`) rồi chạy đường cũ; đặt nút phủ ưu tiên ô gõ thật đó — thanh dò được mà không chứa nó thì leo cây tổ tiên của ô gõ thật tới khung có nút gửi. Kèm log chẩn đoán (tối đa 3 lần/phiên) nêu tên lớp của ô mồi khi ô tìm theo thanh khác ô gõ thật.
2. **Mờ danh sách — thử `cachedItem` trước tiên** — dump biến 1.4.37 cho thấy cả ba lớp ô (`UXInboxMessageCell` / `UXInboxAvatarGroupMessageCell` / `UXInboxZinstantCell`) đều treo sẵn biến/thuộc tính `cachedItem` mà bộ phân giải chưa từng hỏi; nay nó đứng đầu danh sách selector — trúng thì dump lớp của đối tượng + trích mã đoạn + ghi đường thắng chạy nguyên như cũ.
3. **Dò action-sheet — nhận đúng mã hoá đã đo** — móc `presentViewController:animated:completion:` trên `InboxViewController` bị chính luật hình dạng của 1.4.37 chặn vì mã hoá thật trên máy là `v36@0:8@16B24@?28` (bản trước đòi `v40@0:8@16B24@?32`); nay nhận đúng mã hoá đã đo, lệch vẫn chỉ ghi log không gắn.

## Cập nhật 1.4.37

Năm việc từ log test 1.4.36 (anh chốt gói 2026-12-05):

1. **Trị dứt điểm bảng tự kích hoạt** — lỗi đã kết án bằng log: bảng ZUS đang mở mà tai nghe ấn-giữ ở lớp cửa sổ vẫn NHẬN các chạm ngay trên bảng (điểm (140,781) và (333,761), trúng dải thanh tab) rồi hiện bảng lần hai từ InboxViewController trong khi bản đầu còn chưa đóng → bảng nhảy sai chỗ, tắt không được, phải thoát app. Nay có cờ "bảng đang hiện" + gốc view của bảng: bộ lọc chạm của ấn-giữ tab loại mọi chạm khi bảng đang hiện (cả tai nghe lớp ngoài lẫn tai nghe trên thanh tab — tai này nay cũng qua delegate), `ZUSPresentPanel` chặn mở trùng ở mọi đường vào, `viewDidDisappear` của bảng tắt cờ khi bảng đóng thật, và đóng bảng từ nay có ghi nhật ký.
2. **Săn mô hình ô danh sách** — dò đã thành công (InboxViewController, UICollectionView, 9 ô) nhưng mọi selector mô hình đều trượt trên cả ba lớp ô (`UXInboxMessageCell` / `UXInboxAvatarGroupMessageCell` / `UXInboxZinstantCell`, mỗi ô treo một `InboxListItem`) nên móc phủ mờ không bao giờ được gắn. Nay dump tên biến/thuộc tính của ba lớp ô + `InboxListItem` (mỗi lớp một lần mỗi phiên); bộ phân giải dùng chung hỏi cả ô lẫn `InboxListItem` bằng 10 selector có kiểm tra mã hoá (thêm `viewModel` / `conversation` / `thread` / `inboxItem`), đường thắng được chốt để thử trước và ghi log kèm mã đoạn; móc `layoutSubviews` gắn lên mọi lớp ô đã thấy (tối đa 3 lớp, orig riêng từng lớp, thân áp mờ tách dùng chung giữ nguyên từng dòng) và phân giải lại ở mỗi lần xếp bố cục.
3. **Dò action-sheet của màn hình danh sách (chỉ ghi nhật ký)** — dò vòng trước đã loại menu ngữ cảnh UIKit gốc. Nay móc `presentViewController:animated:completion:` riêng trên lớp `InboxViewController` (hiện `UIAlertController` thì ghi title/message/kiểu/tựa mọi nút) và móc cửa `showChatLabelSettingActionSheetWithLog:` (ghi lần gọi + tham số BOOL) — cả hai kiểm tra mã hoá trước khi gắn, lệch là không gắn.
4. **Đếm ngược — mở rộng dò ô nhập** — bộ quan sát toàn cục bản cũ lắp đủ hai phiên mà 0 dòng bắn dù gõ thật. Nay nghe thêm kênh đổi chữ của `UITextField` chung một đường xử lý, và 6 lần nổ đầu của cả hai kênh đều ghi nguyên trạng trước mọi cổng (tên thông báo, lớp của đối tượng, trạng thái cổng, có khớp ô nhập của đoạn đang mở hay không). Ô nhập nếu là `UITextField` thì vòng này vẫn chỉ dò — bộ máy đặt nút phủ/bắt giữ theo `UITextView`.
5. **Dò danh sách — dừng im lặng** — hai pass %ctor chạy đua: một pass dò thành công còn pass kia vẫn chạy hết 10 lần rồi in dòng "nằm im" như thể tính năng chết. Nay pass nào thấy cờ dò-xong đã bật thì dừng im lặng (chỉ lắp móc nếu thiếu); dòng kết thất bại chỉ in khi cờ vẫn chưa bật ở cuối pass.

## Cập nhật 1.4.36

Sửa lỗi biên dịch của 1.4.35: dòng lấy `visibleCells` trong đường dò danh sách gộp hai kiểu mảng `UITableView`/`UICollectionView` bằng toán tử ba ngôi bị `-Werror` chặn ("incompatible operand types") — đã tách thành hai lệnh gán if/else. **Không đổi tính năng so với 1.4.35.**

## Cập nhật 1.4.35

- SÁU VIỆC từ log test 1.4.34 trên máy anh (4 phiên 23:21→00:46, không crash, không ngoại lệ) + các đính chính bằng mắt của anh — anh chốt gói 2026-12-05 01:06:
  1. **Thông báo cập nhật Zalo — nay TỰ HIỆN KHI MỞ ZALO** — ở 1.4.34 popup chỉ hiện khi anh bấm "Kiểm tra cập nhật ngay" trong bảng: lượt kiểm tra lúc mở máy bị mốc 24 giờ (ghi từ bản 1.4.32) chặn mà đường bị chặn lại im lặng, không log. Nay: kiểm tra mạng thấy bản mới thì **lưu kết quả** (khoá mới `updCache`: bản trên store + ngày phát hành đã định dạng); kiểm tra ra "đã là bản mới nhất" thì **xoá lưu**; bản lưu không còn mới hơn bản máy thì tự xoá. Ở mốc +7s trong %ctor, **trước và bất kể** lượt kiểm tra mạng, hàm mới `ZUSUpdatePresentFromCache` hiện lại popup từ bản lưu (cổng: tổng + bản quyền + công tắc cập nhật; bản đã bấm "Để sau" thì không hiện) và **ghi log quyết định mỗi lần mở**. Phần hiện popup tách thành `ZUSUpdatePresentPopup` dùng chung cho cả hai đường (nút bấm/hành vi giữ nguyên); kiểm tra mạng + mốc 24 giờ + cách ghi mốc của FIX-A giữ nguyên từng dòng.
  2. **Viết-lại chống thu hồi — ỔN ĐỊNH** — log 1.4.34 chứng minh đường chữ đã thông (3 lần "đã giữ bong bóng tin chữ" với mã thật) nhưng anh báo bong bóng "nhảy tùm lum không kiểm soát được": cùng một mã tin bị xử lý lại 3 lần trong một phiên (các đợt đồng bộ bắn lại cùng lệnh thu hồi). Nay có **sổ mã đã xử lý trong phiên** (`gRewriteProcessedIds`): mã đã xử lý thì hàm trả về ngay — không ghi lại chữ, không ép tính lại kích thước, **không gọi gốc** (gọi gốc sẽ lật bong bóng về dòng thu hồi); và chỉ ghi lại chữ + đặt `needUpdateSize` khi nội dung **thật sự đổi**. Log chặn lặp tối đa 6 lần/phiên. Phần còn lại của vùng viết-lại (kể cả bóc vỏ mã FIX-F) giữ nguyên.
  3. **Khoá gửi nhầm — mở tạm bằng THEO DÕI CHẠM trực tiếp** — bộ nhận diện ấn giữ `UILongPressGestureRecognizer` 2 giây trên lớp phủ **không bao giờ kích hoạt được** trên máy anh (0 dòng "đã mở tạm" qua cả 1.4.30 lẫn 1.4.34; anh phải vào bảng tắt hẳn). Nay lớp phủ là **UIControl** (lớp mờ thành view con không nhận chạm, nhãn giữ nguyên — hình ảnh không đổi): chạm xuống → bắt đầu đếm 2 giây bằng NSTimer + ghi log; nhấc tay/chạm ra ngoài/huỷ → huỷ đếm + ghi log; đủ 2 giây → gỡ phủ + mở tạm cho lần vào đó, đúng dòng log "đã mở tạm" cũ. Phương thức recognizer cũ bị xoá; 3 phương thức chạm mới nằm trên cùng lớp xử lý `ZUSFeatureHandler`. Chống xung đột ấn-giữ thanh tab (FIX-1) giữ nguyên.
  4. **GỠ làm mờ TRONG ĐOẠN CHAT** — theo chốt của anh 2026-12-05 ("cảm thấy ko làm dc thì bỏ, chỉ che mờ ở ngoài thôi") và đúng bằng chứng 3 vòng: 1.4.30 mờ trúng avatar 24×24, 1.4.32 mờ nguyên khung chứa cả ô, 1.4.34 khung bong bóng {0,0} 8/10 lần kèm giật — gốc rễ là đánh nhau với tái dùng ô + tự xếp bố cục của Zalo ngay lúc hiện tin. Đã gỡ: hai móc hiển thị/tái dùng của F2, hàm áp mờ theo ô, bộ chọn bong bóng v3, đường chạm-mở bằng Face ID, ghi uid lười trong đó, và hai lời gọi lắp móc ở %ctor. **GIỮ NGUYÊN** cho làm mờ ở danh sách (F4 dùng chung): công tắc tổng "Làm mờ tin nhắn người chỉ định" + hàng trong bảng, mục chỉ định theo đoạn (cờ `blurchat`), sổ uid `blurUids`, và các hàm dùng chung. Chân mục "Gửi an toàn & làm mờ" trong bảng đã sửa một dòng cho đúng: làm mờ nay chỉ ở danh sách.
  5. **Danh sách đoạn chat — ba việc**: (a) **Dò v3, ghi lại toàn bộ chuỗi** — hai vòng trước đều chết ở bước dò mà log cụt ("chưa dò xong" trơn): nay lấy bộ điều khiển tab bằng đúng đường của bộ máy ẩn tab (quét cửa sổ khoá qua `connectedScenes`; dự phòng delegate của thanh tab), **duyệt mọi tab**, mở gói điều hướng lấy VC trên cùng, ghi chuỗi: lớp của từng VC + nó có `UITableView` hay `UICollectionView` hay không có bảng; ứng viên có bảng đang có ô hiện thì dò cấu trúc ô như cũ (cây con, selector mô hình, uid, độ dài tên) rồi bàn giao cho móc `layoutSubviews` + hàm áp mờ sẵn có (không đổi). Dò hụt thì dòng kết "đã thử 10 lần" **in kèm chuỗi VC lần cuối**. (b) **Cửa chạm menu có luật hình dạng riêng** — `contextMenuView:didTapAtItemType:` ở 1.4.34 bị loại oan: luật cũ áp nhầm khuôn cửa parse (đòi tổng 5 tham số, đọc tham số ở chỉ số 3/4) trong khi mã hoá thật `v32@0:8@16q24` là void + đúng 2 tham số thật (object + số nguyên) ở chỉ số 2/3. Nay luật riêng: trả về `v`, tổng 4 tham số, chỉ số 2 là `@`, chỉ số 3 là `q`/`l` — mã hoá trên đạt. (c) **Dò cửa menu của màn hình danh sách (chỉ ghi log)** — một lần mỗi phiên: liệt kê method của `ContextMenuHelper` có "Menu" mà không phải cửa `ContextViewModels`; và khi bộ dò tìm thấy màn hình danh sách thì liệt kê method của lớp màn hình đó có "longPress"/"actionSheet"/"contextMenu" trong tên kèm mã hoá, cộng kiểm tra đường menu ngữ cảnh UIKit gốc (`contextMenuConfigurationForRowAtIndexPath:` / `...ForItemAtIndexPath:` — VC tự khai hay delegate của bảng). **Không** gắn mục menu qua cửa mới nào ở vòng này — log này là đích ngắm cho vòng sau.
  6. **Gửi đếm ngược — bộ kích hoạt TOÀN CỤC** — bộ quan sát "vũ trang theo ô nhập lúc mở đoạn" của FIX-E **không bắn phát nào** trong hai bản liền (anh xác nhận có gõ thật: không hiện icon chờ, bấm gửi là đi luôn; log 0 dòng dò có-chữ). Nay: **một** bộ quan sát duy nhất nghe `UITextViewTextDidChangeNotification` của **mọi** ô nhập (`object=nil`), lắp một lần ở %ctor cạnh các bộ lắp khác; lúc sự kiện nổ mới phân giải ô nhập của đoạn đang mở bằng bộ máy sẵn có (`ZUSCountdownResolveTextView`) và đối chiếu danh tính — đúng ô đó + có chữ thì ghi log (tối đa 6 lần/phiên), chạy vòng dò cây nút sẵn có và thử đặt nút phủ như cũ; hết chữ thì chỉ dò theo ngân sách cũ. Bộ tìm nút, đặt phủ, bắt giữ/đếm/huỷ/hết giờ/kho giữ/khôi phục giữ nguyên từng dòng; cổng công tắc giữ nguyên.
- Kỷ luật giữ bộ chuẩn: các dòng bị xoá/đổi của Tweak.x được kê theo đúng 8 rổ đã chốt trước (phiên bản / cache cập nhật / chặn lặp viết-lại / đi lại dây khoá gửi / gỡ làm mờ trong đoạn / thay đường dò danh sách / sửa luật cửa chạm / thay bộ kích hoạt đếm ngược) và kèm khi giao; ZUSAssets.h và 3 module (ZUSVoice/ZUSAnon/ZUSAIR) giữ nguyên từng byte; ZUSShared.h chỉ thêm đúng 1 khoá `updCache` (cả hai bản sao khớp MD5).

## Cập nhật 1.4.34

- MỜ DANH SÁCH — HOÀN THIỆN + MỤC MENU ẤN GIỮ (anh chốt 2026-12-04 21:44–21:57, sau khi duyệt 2 ảnh minh hoạ):
  1. **Áp mờ nhận cả hai sổ** — móc `layoutSubviews` của ô danh sách (đường dò qua thanh tab của 1.4.33 giữ nguyên) nay coi là được chỉ định khi mã đoạn nằm trong **sổ uid người chỉ định** (đoạn 1-1) **hoặc** có cờ **blurchat theo đoạn** (nhóm) — khớp đúng cách làm mờ trong đoạn chat quyết định. Cổng (tổng + làm mờ) tắt, hoặc ô tái dùng không trích được mã đoạn, thì lớp mờ cũ bị gỡ — hết mờ thừa. Lớp mờ phủ đúng nhãn xem trước (nới nhẹ 4/2pt quanh nhãn); tên + avatar + giờ giữ rõ. Log quyết định ghi đủ hai phía, mỗi phía tối đa 10 lần đầu/phiên: phủ mờ kèm khung nhãn trong ô; không chỉ định thì ghi bỏ qua.
  2. **Mục "Làm mờ dòng này" / "Bỏ làm mờ" trong menu ấn giữ của danh sách** — menu sẵn của Zalo (có "Đánh dấu đã đọc"). Cách làm: (a) dò một lần mỗi phiên — liệt kê mọi method của `ContextMenuHelper` có tên chứa `ContextViewModels` kèm mã hoá kiểu, chỉ ghi log; (b) gắn móc những cửa đạt **kiểm tra hình dạng lúc chạy** (trả về object + đúng 2 tham số object — khuôn cửa chat `parseToContextViewModels:chat:` mà Anonymous đã chứng minh trên Zalo 26.11; bài học #54: không đạt thì chỉ ghi log, không móc), cộng thêm một `ContextMenuViewModel` mang `menuType` riêng 99073 với tiêu đề theo trạng thái hiện tại; ngữ cảnh chat (ChatEntity/MessageTableItem) bị bỏ qua vì Anonymous lo phần đó; (c) chạm được dẫn qua `contextMenuView:didTapAtItemType:` của MenuButton (cùng cửa Anonymous dùng — hai móc chuỗi qua orig, mỗi móc chỉ nhận menuType của mình) và `configCell:atIndexPath:` để ép icon con mắt. Chạm: ghi/bỏ chỉ định vào đúng hai sổ (1-1 → sổ uid; nhóm → cờ blurchat; bỏ mờ thì dọn cả hai sổ), nạp lại prefs, rồi bắt mọi ô đang hiện chạy lại layout — **mờ liền / bỏ mờ liền**, không hỏi lại, không cần thoát ra vào lại, đúng spec anh chốt. Tín hiệu nhận biết nhóm (isGroup/gtype…) được ghi kèm trong log chạm để vòng sau đối chiếu. Vì chưa có log máy thật của 1.4.33, mọi cửa menu đều có log quyết định riêng — log vòng này sẽ chốt cửa nào thật sự dựng menu danh sách.
- Kỷ luật giữ bộ chuẩn: ngoài vùng F4 (móc layoutSubviews + khối menu mới) + 1 dòng mô tả ở chân mục "Gửi an toàn & làm mờ" trong bảng + các dòng phiên bản/mô tả, mọi thay đổi đều là CHÈN THÊM trên bộ 1.4.33 (bản phát hành lại đã gồm icon thương hiệu Anonymous); ZUSAssets.h và 3 module (ZUSVoice/ZUSAnon/ZUSAIR) giữ nguyên từng byte; bằng chứng diff cơ học kèm khi giao.

## Cập nhật 1.4.33

- SÁU SỬA từ log test 1.4.32 trên máy anh (2026-12-04 18:46–21:02; bản đó không crash, Zalo chạy ổn cả 5 phiên):
  1. **Thông báo cập nhật Zalo (FIX-A)** — lần kiểm tra duy nhất ở 1.4.32 (18:46:55) đọc bản cài là "261102.1": Zalo báo `CFBundleShortVersionString` ở **dạng nén** (dòng dò gộp in đúng biểu thức đó cũng ra "261102.1"), trong khi App Store dùng dạng chấm "26.11.02.1" — so thẳng thì 261102 > 26 nên kết luận nhầm "đã là bản mới nhất", không popup, và mốc 24 giờ đã ghi trước khi hỏi mạng còn chặn luôn các phiên sau. Nay: nắn dạng nén 6 số (YYMMDD.b) về dạng chấm ngay trong vùng F5 trước khi so; chỉ ghi mốc 24 giờ **sau khi** lấy + đọc được dữ liệu thật (cả hai phiên bản đều có và đọc ra số) — lỗi mạng/dữ liệu lạ thì không tính lượt, lần mở sau tự thử lại.
  2. **Làm mờ — bộ chọn bong bóng v3 (FIX-B)** — 1.4.32 chọn trúng khung chứa của cả ô {390×46..168} nên mờ cả avatar + tên (ảnh anh gửi). V3: neo theo **nhãn chữ** (nhãn trùng chữ tin đọc từ entity; không có thì nhãn dài nhất, hoà thì nhãn thấp hơn; loại cây Avatar + view của ZUS), rồi leo lên view cha chừng nào còn ôm sát nhãn (mỗi phía nới ≤ 34pt, rộng ≤ 80% ô, cao ≤ cao hiện tại + 40, không leo tới ô/contentView). Dự phòng: luật view lớn nhất cũ + trần rộng 80%. Log bong bóng nay kèm độ dài chữ của nhãn neo (không ghi nội dung).
  3. **Mờ danh sách — đường dò mới (FIX-C)** — đường cũ quét cây VC từ gốc cửa sổ khoá: 5 phiên × 10 lần đều không tới được bảng Inbox. Nay lấy bộ điều khiển tab như bộ máy tab sẵn có (gốc cửa sổ là UITabBarController; dự phòng delegate của thanh tab do ZUSFindTabBar tìm), inbox = VC tab đầu tiên (mở gói UINavigationController lấy topViewController), rồi dò bảng/cấu trúc ô như cũ. Log thành công nay ghi rõ đường dò + số ô đang hiện.
  4. **Khoá gửi — hết thoát im lặng (FIX-D)** — ZUSSendLockApply nay ghi log (tối đa 6 lần/phiên) từng thành phần của cổng khi chưa phủ được: công tắc chính, công tắc tổng khoá gửi, cờ chỉ định theo đoạn, cờ đã-mở-tạm, kèm mã đoạn; thêm 1 dòng riêng khi chưa rõ mã đoạn. Hành vi không đổi (chỉ thêm log).
  5. **Đếm ngược — dò theo sự kiện đổi chữ (FIX-E)** — ở 1.4.32 mọi vòng dò đều chạy lúc ô trống (thanh chỉ có 4× PromoteButton + TypoButton — nút chung của thanh công cụ, không phải nút gửi) và vòng dò lúc có chữ không bao giờ chạy. Nay nhánh quan sát đổi chữ chia rõ: **có chữ** → đặt nút phủ (bên trong tự dò cây nút ở trạng thái có-chữ); **hết chữ** → chỉ chạy vòng dò trạng thái trống theo ngân sách log riêng. Dòng "nút gửi được chọn" (kèm targets/actions) chỉ còn ghi ở trạng thái có chữ.
  6. **Viết-lại chống thu hồi — bóc vỏ mã tin (FIX-F)** — cửa `updateUndoMessageContent:` đã chạy thật 14 lần ở 1.4.32 (cổng mở đủ, toàn media) nhưng 0 lần ghi được mã: `ZUSRewriteMessageId` chỉ nhận NSString/NSNumber trong khi `entity.messageId` trên Zalo 26.11 là **object bọc lớp MessageId** (chính bài học kho 1.4.28). Nay hàm này đưa giá trị qua `ZUSVaultUnwrapID` và dự phòng cả bộ `ZUSVaultEntityID` — sửa một hàm là thông cả bốn cửa viết-lại (ghi sổ media, giữ bong bóng, giữ file, huy hiệu). Kèm: cờ tự thu hồi đọc cả hai cách viết ivar (`_isRecallDelByMySelf` và `__isRecallDelByMySelf`); thêm log chẩn đoán khi media/tin chữ bị thu hồi mà vẫn không bóc được mã. Kỳ vọng ở log vòng này: các đợt đồng bộ thu hồi lúc mở app sẽ in dòng "viết-lại: đã ghi mã media bị thu hồi …" nếu mã bóc được.
- Kỷ luật giữ bộ chuẩn: ngoài các điểm sửa kể trên (vùng F5, bộ chọn bong bóng, đường dò danh sách, nhánh quan sát đếm ngược + cổng log nút chọn, thân hàm lấy mã viết-lại + 2 điểm gọi cờ tự thu hồi), mọi thay đổi đều là CHÈN THÊM trên bộ 1.4.32; ZUSAssets.h (icon Anonymous mới) và 3 module giữ nguyên từng byte; bằng chứng diff cơ học kèm khi giao.

## Cập nhật 1.4.32

- SỬA LỖI BUILD của 1.4.31 (theo log build anh gửi 2026-12-04): hai dòng đệm icon của nút phủ đếm ngược — `overlay.imageEdgeInsets` (Tweak.x:6445) và `overlay.titleEdgeInsets` (Tweak.x:6446), thêm ở 1.4.31 cho icon đồng hồ cát — là API Apple đã đánh dấu bỏ từ iOS 15.0; trên SDK mới nhất + Theos `-Werror` đây là lỗi cứng nên cả 2 kiến trúc arm64/arm64e đều chết đúng ở 2 dòng này, trong khi ZUSAnon.m / ZUSAIR.m / ZUSVoice.m biên dịch sạch. Sửa: bỏ hẳn 2 dòng đệm — bố cục mặc định của UIButton vốn tự xếp ảnh trước + chữ sau, icon đồng hồ cát và số giây vẫn nằm cạnh nhau như minh hoạ, không cần đệm tay. Đã quét lại toàn bộ phần code mới của 1.4.31: không còn API bị bỏ nào khác (hai chỗ `sharedApplication` bắt được là `applicationState` và `openURL:options:` — đều là API hiện hành). Ngoài 2 dòng bị bỏ + các dòng phiên bản/mô tả, **không đổi bất kỳ dòng code nào** so với 1.4.31 (đã kèm icon Anonymous mới trong bản phát hành lại); toàn bộ tính năng 1.4.31 giữ nguyên. Nếu build vẫn dừng ở chỗ khác, anh gửi tiếp log build, em sửa ngay vòng kế.

## Cập nhật 1.4.31

- SỬA 3 LỖI GỐC từ log test 1.4.30 (2026-12-04): (FIX-1) **Khoá gửi nhầm** — ấn giữ 2 giây để mở khoá bị tai nghe "ấn-giữ thanh tab mở bảng" cướp chạm ở 0,5 giây (dải nhận diện dự phòng 95pt dưới đáy chồng đúng thanh nhập) nên bảng ZUS bật lên thay vì mở khoá; nay delegate của tai nghe lớp ngoài bỏ qua mọi chạm nằm trong thanh nhập đoạn chat (chuỗi lớp KBChatInputComponentView/KBToolbarView hoặc trúng lớp khoá gửi/nút phủ đếm ngược), ghi log 10 lần đầu — chạm ở thanh tab thật ngoài đoạn chat giữ nguyên hành vi. (FIX-2) **Làm mờ** — bộ chọn bong bóng cũ chỉ nhìn con trực tiếp của contentView nên chọn trúng ZAvatarView 24×24 (log 1.4.30) khiến tin không mờ; nay quét đệ quy cả cây view của ô tin, loại view lớp chứa "Avatar" + các thẻ của ZUS, ưu tiên view lớn nhất có chứa UILabel đã có chữ, dự phòng view lớn nhất ≥ 40×18. (FIX-3) **Sổ uid làm mờ hết nhiễm** — bản cũ ghi uid theo cờ đoạn đang theo dõi nên chuyển đoạn nhanh/xem nhóm ghi sai 4 uid; nay chỉ ghi khi mã đoạn đang theo dõi đúng bằng uid người gửi (đoạn 1-1 thật) và đoạn đó được chỉ định, bỏ qua thì ghi log rõ lý do.
- ĐẾM NGƯỢC: (F3a) chọn thời gian bằng **bảng chọn** 5/10/15/30/60 giây (dòng "Thời gian đếm ngược" trong bảng, giá trị hiện tại có dấu ✓) thay vòng chạm-để-đổi. (F3b) bộ tìm nút gửi **viết lại**: bản cũ lấy nút phải nhất nên bám nhầm PromoteButton — nút phủ không bao giờ đặt được (log 1.4.30: 0 lần đặt); nay loại hẳn PromoteButton, ưu tiên nút đang hiện khi ô có chữ, kèm log dò toàn bộ cây nút trong thanh nhập (3 lần ô trống + 3 lần có chữ) và log một lần mỗi phiên targets/actions của nút được chọn để chốt cơ chế bấm gửi. Nút phủ khi đếm nay hiện **icon đồng hồ cát trắng kèm số giây**; hết giờ hoặc huỷ là xoá sạch icon + số + nền, nút gửi gốc của Zalo hiện lại nguyên vẹn.
- MỚI (F4) **làm mờ ở danh sách đoạn chat**: cùng công tắc "Làm mờ tin nhắn người chỉ định" và cùng sổ uid — ZUS dò cấu trúc ô của InboxViewController (log tiền tố "mờ danh sách:": lớp ô, cây view con, selector mô hình, uid, độ dài tên — không ghi nội dung xem trước) và khi dò được đường lấy uid thì móc layoutSubviews của lớp ô đó để phủ mờ đúng **nhãn xem trước** của người được chỉ định (tên + avatar giữ rõ). Đây là vòng dò + thử áp đầu tiên trên Zalo 26.11 — kết quả do log trên máy anh quyết định.
- MỚI (F5) **thông báo cập nhật Zalo**: bảng ZUS có mục "Cập nhật Zalo" — công tắc "Tự kiểm tra cập nhật Zalo" (mặc định BẬT) + dòng "Kiểm tra cập nhật ngay". Mỗi ngày ZUS tự kiểm tra một lần khi mở Zalo qua API tra cứu công khai của Apple; có bản Zalo mới là hiện thông báo ngay trong Zalo (số bản mới + ngày phát hành dd/MM/yyyy + bản đang cài) — "Cập nhật" mở trang App Store của Zalo, "Để sau" tắt nhắc cho đúng bản đó mãi. Mọi lần kiểm tra đều ghi log tiền tố "cập nhật:". Nửa "ZUS tự cập nhật" vẫn để dành như anh dặn, chưa làm.
- Ngoài các điểm sửa kể trên (điểm chạm delegate của FIX-1, bộ chọn bong bóng của FIX-2, cổng ghi uid của FIX-3, dòng chọn giờ + nhánh xử lý + bộ tìm nút gửi + hiển thị nút phủ của F3), mọi thay đổi đều là CHÈN THÊM trên bộ 1.4.30; 45 cửa chặn, kho, bản quyền và 4 khối gộp giữ nguyên từng dòng.

## Cập nhật 1.4.30

- SỬA LỖI BUILD của 1.4.29 (theo log build anh gửi 2026-12-04): `ZUSAnon.m:298` gọi `ZUSAnonEditedCount()` — dòng log "đã lưu bản sửa" của Anonymous thêm ở 1.4.28 — ở vị trí TRƯỚC định nghĩa của hàm (dòng 335) mà không có khai báo trước; dưới `-Werror` đây là lỗi cứng "call to undeclared function" kèm "static declaration follows non-static declaration". Lỗi thuộc phần chẩn đoán của 1.4.28 — bản 1.4.28 chưa từng build riêng nên tới 1.4.29 mới lộ. Sửa đúng 1 dòng: thêm khai báo trước `static NSUInteger ZUSAnonEditedCount(void);` ở đầu file ZUSAnon.m, và quét lại cùng mẫu lỗi trên cả 4 file nguồn (ZUSAnon/ZUSVoice/ZUSAIR/Tweak.x) — không còn chỗ nào khác (hai điểm quét tưởng nghi ở ZUSVoice/Tweak.x đều có khai báo trước sẵn). Ngoài dòng đó + các dòng phiên bản/mô tả, **không đổi bất kỳ dòng code nào** so với 1.4.29; 3 tính năng mới (khoá gửi nhầm, làm mờ, gửi đếm ngược) giữ nguyên. Nếu build vẫn dừng ở file khác, anh gửi tiếp log build, em sửa ngay vòng kế.

## Cập nhật 1.4.29

- BA TÍNH NĂNG MỚI (anh chốt 2026-12-04 — gộp cả ba vào một bản, mỗi tính năng một công tắc riêng, mặc định TẮT; bật trong bảng ZUS → tab Riêng tư → mục "Gửi an toàn & làm mờ"):
  1. **Khoá gửi nhầm** — chỉ định từng đoạn chat trong mục cài riêng của đoạn ("Khoá gửi đoạn này"): mở đoạn ra là thanh nhập bị phủ một lớp mờ có nhãn, không gõ/gửi gì được; ấn giữ 2 giây thì mở tạm cho lần vào đó; đổi sang đoạn khác rồi quay lại là khoá lại. Chống gửi nhầm nội dung vào đoạn nhạy cảm.
  2. **Làm mờ tin nhắn người chỉ định** — chỉ định đoạn chat ("Làm mờ đoạn này") thì mọi tin ĐẾN trong đoạn bị phủ mờ đúng phần bong bóng — tên người gửi và avatar vẫn rõ như yêu cầu; chạm vào lớp mờ, xác thực Face ID xong mới đọc được, và chỉ mở cho lần vào đó. Khi đoạn được chỉ định, ZUS ghi nhận uid của người kia để từ đó tin của họ ở các đoạn khác (kể cả nhóm) cũng bị mờ theo uid. Móc hiển thị là móc RIÊNG của tính năng này, kiểm tra chữ ký trước khi móc, chuỗi orig với lớp viết-lại (mỗi tầng gọi orig đúng một lần); quyết định mờ/không được ghi log 10 lần đầu để đối chiếu.
  3. **Gửi đếm ngược** — KHÔNG móc hàm gửi nào (cửa gửi chưa dò ra): ZUS đặt một nút trong suốt của mình đè đúng lên nút gửi thật. Chạm gửi với ô nhập có chữ: tin bị GIỮ, nút hiện số giây đếm ngược (5/10/15/30/60 giây — chạm dòng "Thời gian đếm ngược" trong bảng để đổi vòng), chạm nút lần nữa trong lúc đếm là HUỶ và chữ quay về ô nhập; hết giờ ZUS trả chữ vào ô và tự bấm nút gửi thật. Tin đang giữ được cất vào prefs (khoá cdPending) ngay khi bắt giữ — app chết giữa chừng thì lần mở đoạn đó sau, chữ tự quay về ô nhập, không mất. Ô nhập trống thì chạm vẫn chuyển thẳng cho nút thật (giữ nguyên hành vi, vd nút micro).
- Kỷ luật giữ bộ chuẩn: toàn bộ thay đổi trong Tweak.x của vòng này là CHÈN THÊM trên bộ 1.4.28 (vùng tính năng mới + vài dòng keo ở bảng/%ctor) — các dòng bị sửa duy nhất là dòng phiên bản; bằng chứng diff cơ học kèm khi giao. Ba tính năng đều thoát sớm khi công tắc tắt nên không bật thì hành vi như 1.4.28.
- Cách thử: cài bản này (thay 1.4.28), mở Zalo dùng bình thường trước — tốc độ mở app/mở chat phải như cũ. Rồi bật từng công tắc ở mục "Gửi an toàn & làm mờ": (a) Khoá gửi — vào mục cài riêng của một đoạn, gạt "Khoá gửi đoạn này", quay ra mở lại đoạn: thanh nhập phải bị phủ; ấn giữ 2 giây để mở tạm. (b) Làm mờ — gạt "Làm mờ đoạn này" ở một đoạn 1-1, nhờ người kia nhắn tới: tin của họ bị mờ, chạm vào thì hỏi Face ID. (c) Đếm ngược — bật "Gửi đếm ngược", gõ một tin rồi chạm gửi: tin chưa đi ngay, nút hiện số đếm; chạm lại để huỷ thử một lần, để hết giờ thử một lần. Xong gửi ZUS.log — các tiền tố "khoá gửi:", "làm mờ:", "đếm ngược:", "thanh nhập:" cho biết từng khâu bám được tới đâu.

## Cập nhật 1.4.28

- SỬA GỐC 4 ĐIỂM theo log test 1.4.27 trên máy anh (2026-12-03 18:14 — bản đó không crash, Zalo chạy ổn; hỏng là 3 tính năng vì 3 nguyên nhân riêng):
  1. **Kho Giọng chết vì cổng ở tầng lắp** — `ZUSVoiceInstall` trả về ngay khi công tắc tắt tại thời điểm lắp, mà hàm này chỉ được gọi lúc Zalo vừa mở (giây 1 và 7), khi khoá mới còn mặc định tắt → toàn bộ móc (ô menu +, injector PCM) không bao giờ được lắp, module không có nổi một dòng log cả buổi. Bản này: bỏ cả hai cổng tầng lắp (hàm lắp + chuỗi thử lại), lắp vô điều kiện như 3 module còn lại, thêm dòng log "Kho Giọng: lắp module" xác nhận; công tắc chỉ xét theo từng sự kiện như thiết kế gốc (ô menu tự ẩn khi tắt, tiêm PCM/tuỳ chỉnh thời lượng tự về gốc khi tắt).
  2. **Anonymous thêm mắt chẩn đoán** — bản cũ module chỉ có 2 dòng log (lắp móc + xoá toàn bộ) nên log không cho biết đường menu ấn-giữ có chạy không. Bản này ghi: 10 lần chạy đầu của móc dựng menu (kèm công tắc, dạng kết quả, số mục, tin có sửa được không), mỗi lần thêm mục thành công, mỗi lần chạm mục Anonymous, mỗi lần mở trình sửa và mỗi lần lưu bản sửa. Code xác nhận không hề phân biệt tin của mình/người khác — lần test tới log sẽ chỉ đích danh điểm rớt nếu còn.
  3. **Viết-lại hết điểm mù** — móc `updateUndoMessageContent:` nay ghi 8 lần chạy đầu tiên BẤT KỂ công tắc, kèm trạng thái cổng (chính/chống thu hồi/viết-lại) và loại tin. Chỉ ghi thêm, hành vi không đổi. Nếu lần test tới vẫn 0 dòng trong khi công tắc bật → cửa này không nằm trên luồng thu hồi thật của Zalo 26.11, vòng sau sẽ dò tiếp các cửa anh em (parser ở đường kho đã mang entity còn nguyên nội dung gốc — hướng dự phòng).
  4. **Kho bóc được mã tin thật** — log dò cho thấy `messageId` của entity là một OBJECT BỌC (class `MessageId`), không phải chữ/số, nên cả lưới item lẫn đoạn lấp của 1.4.26 đều trượt, khoá chống trùng vẫn rơi về dự phòng nội dung|link-avatar. Bản này thêm bộ bóc vỏ (`ZUSVaultUnwrapID`: stringValue → longLongValue → khoá "value") và thử lần lượt messageId/globalId/clientId trên entity (`ZUSVaultEntityID`); vòng dò in thêm dòng "mã bóc vỏ" để đối chiếu.
- Kỷ luật giữ bộ chuẩn: mọi thay đổi trong Tweak.x của vòng này đều là CHÈN THÊM (trừ các dòng phiên bản); phần thay thế chỉ nằm trong hai file module mới (ZUSVoice.m, ZUSAnon.m) — bằng chứng diff kèm khi giao.
- Cách thử: cài bản này, tắt hẳn Zalo mở lại; bật cả 4 công tắc ở mục Mở rộng trước khi test. Kho Giọng: mở một đoạn chat, bấm + xem có ô Kho Giọng, mở Quản lý Kho Giọng nhập thử 1 file nhạc. Anonymous: ấn giữ một tin nhắn CỦA NGƯỜI KHÁC → phải thấy mục Anonymous → sửa thử → lưu. Viết-lại: nhờ người khác thu hồi 1 tin chữ + 1 ảnh. Xong gửi ZUS.log — các dòng mới "Kho Giọng: lắp module", "Anonymous: dò menu", "viết-lại: cửa ... ĐÃ CHẠY", "kho dò: ... khoá id:..." sẽ kết luận từng điểm.

## Cập nhật 1.4.27

- SỬA LỖI BUILD của 1.4.26 (theo log build anh gửi 2026-12-03): `ZUSModBridge.h` khai báo `nullable id ZUSModPref(...)` và `void ZUSModSetPref(..., nullable id value)` — `nullable` dạng TIỀN TỐ không hợp lệ cho hàm C thuần (bài học #48 trong sổ lỗi: hàm C phải dùng hậu tố `_Nullable` SAU kiểu; phần định nghĩa trong Tweak.x vốn đã viết đúng hậu tố, chỉ header lệch nên mọi nơi gọi hàm đều báo undeclared). Sửa đúng 2 dòng trong header sang `id _Nullable` / `id _Nullable value`, khớp định nghĩa. Quét lại toàn bộ code mới: hai chỗ `nullable` còn lại đều ở vị trí hợp lệ (tham số method trong ZUSVoice.m, thuộc tính @property trong ZUSAIR.m). Ngoài 2 dòng header + các dòng phiên bản/mô tả, **không đổi bất kỳ dòng code nào** so với 1.4.26 — nếu build vẫn báo lỗi ở module nào, anh gửi tiếp log build, em sửa ngay vòng kế.

## Cập nhật 1.4.26

- GỘP CẢ 4 KHỐI (anh chốt 2026-12-03 "gộp cả 4 khối luôn", làm trên bộ 1.4.24 + phần dò của 1.4.25): toàn bộ code 1.4.24 giữ nguyên từng dòng hành vi — Tweak.x chỉ THÊM vùng mới (cầu nối module + lớp viết-lại + nối entity vào kho + mục bảng + lời gọi ở %ctor); các dòng bị xoá duy nhất là dòng số phiên bản. Bốn khối mới đều mặc định TẮT, bật trong bảng ZUS → tab Riêng tư → mục "Mở rộng — các khối mới":
  1. **Chống thu hồi viết-lại (thử nghiệm)** — port cơ chế của ZolaRK vào lõi ZUS: móc `UndoChatProcessor.updateUndoMessageContent:` để viết lại entity (tin chữ: giữ nội dung gốc + thẻ "[Tin nhắn đã bị thu hồi]", xoá cache mention/RTF; tin media: ghi mã vào sổ `Application Support/ZUS/RecalledMediaIds.plist`), móc `ALFileTableItemCell.deleteFileForChat:` (media đã ghi sổ thì không cho xoá file), `BaseChatTVC.provider:didUndoItem:replaceByNewItem:` (nuốt undo hiển thị cho media), `ALChatTableItemCell.displayTalkTableItem:...` + `prepareForReuse` (huy hiệu đỏ "Đã thu hồi"). Mọi cửa đều kiểm tra chữ ký (số/kiểu tham số, kiểu trả về) trước khi móc — sai là bỏ qua và ghi log. Cửa `ChatUIManager.handleUpdateUndo...` KHÔNG đụng (cơ chế chặn hiện có đã giữ — tránh xung đột hai cơ chế trên cùng một cửa). Tin do chính mình thu hồi để Zalo xử lý như gốc.
  2. **Kho Giọng** (file riêng `tweak/ZUSVoice.m`, port từ ZolaVoice + ZolaVoicePCMInjector của ZolaRK): ô "Kho Giọng" trong menu + của chat; nhập file nhạc hoặc gói .zip vào `Application Support/ZUS/VoicePacks`; tiêm PCM vào `AVAudioSinkNode` để Zalo tự mã hoá AAC và tải lên như tin thoại thật; thời lượng hiển thị tuỳ chỉnh (lưu qua prefs ZUS). Quản lý gói: bảng ZUS → "Quản lý Kho Giọng". Đã vá bẫy hiệu năng của bản gốc: vòng thử gắn móc nay chạy ở queue nền, trần 20 lần, dò class bằng so khớp chuỗi C (bản gốc quét lại danh sách class trên luồng chính mỗi giây, vô hạn).
  3. **Anonymous** (`tweak/ZUSAnon.m`, port từ ZolaMsgEditor): ấn giữ tin nhắn → mục "Anonymous" → sửa nội dung hiển thị (chỉ trên máy mình), lưu ở `Application Support/ZUS/EditedMessages.plist`, khôi phục gốc từng tin hoặc xoá toàn bộ ở bảng ZUS.
  4. **AI tự trả lời** (`tweak/ZUSAIR.m`, port từ ZolaAIReply): nhiều nhà cung cấp tương thích OpenAI, khoá API trong Keychain (service `com.anhdang.zalounseen.aireply`), chuyển nhà cung cấp khi lỗi, tự tạm dừng khi 401/403, danh sách cho phép mặc định TRỐNG (= không trả lời ai), chế độ nhóm chỉ khi được nhắc tên, giữ đủ các lớp chống trả lời nhầm của bản gốc. Cấu hình: bảng ZUS → "Cấu hình AI tự trả lời".
- Chữa kho tin đã thu hồi bằng ENTITY: `ZUSVaultCapture` nay lấy entity (`item.chatEntity`) ngay từ đầu và LẤP CHỖ TRỐNG: chữ gốc từ `originTextRecallMsg`/`message`, khoá chống trùng ưu tiên `messageId` thật của entity (điểm mù 1.4.24: khoá dự phòng nội dung|link-avatar va nhau làm tin mới bị nuốt ở nhánh trùng), entity tham gia lưới rộng trích mã người gửi/mã đoạn/tên nhóm. Kết quả lưới cũ không bị đè — chỉ lấp khi còn trống.
- Chống lag (cam kết với anh): bỏ hẳn phần dịch giao diện tiếng Trung của ZolaRK (cơ chế tốn hiệu năng nhất của họ — móc toàn cục mọi nhãn/nút); mọi móc mới thoát ngay về orig khi công tắc tắt; không quét danh sách class trên luồng chính lúc mở app; ghi đĩa chỉ khi có sự kiện hiếm (mã media mới, bản sửa mới). Máy Lite (máy yếu) không nạp 4 khối này.
- Cách thử: cài bản này (thay 1.4.24/1.4.25), mở Zalo dùng bình thường — trước tiên để ý tốc độ mở app/mở chat phải như cũ; rồi vào bảng ZUS bật thử từng khối: viết-lại → nhờ người khác (hoặc tài khoản phụ) thu hồi một tin chữ và một ảnh trong chat với anh; Kho Giọng → mở menu + trong chat, nhập một file nhạc rồi gửi thử; Anonymous → ấn giữ một tin nhắn, sửa thử; AI → chỉ cấu hình khi có sẵn khoá API. Xong gửi ZUS.log — các tiền tố "viết-lại:", "Kho Giọng:", "Anonymous:", "AI:", "dò gộp:", "kho dò:" cho biết từng khối đã gắn móc và chạy ra sao.
- LƯU Ý THẬT: bản này rất lớn (3 file module mới ~4.900 dòng port + ~450 dòng lõi) và chưa qua biên dịch thật — lần build đầu trên GitHub có thể báo lỗi ở module mới; nếu vậy anh gửi em log build, em sửa ngay ở bản vá tiếp theo. Bộ 1.4.24 vẫn là đường lui an toàn.

## Cập nhật 1.4.25

- VÒNG DÒ GỘP ZOLARK (anh chốt 2026-12-03): vòng đầu của kế hoạch gộp các cơ chế lấy được từ tweak ZolaRK vào ZUS — chống thu hồi kiểu viết-lại, Kho Giọng (gửi file nhạc thành tin thoại), Anonymous (sửa nội dung hiển thị cục bộ của tin nhắn), AI tự trả lời; bỏ hẳn phần dịch giao diện tiếng Trung của họ, bỏ theme bong bóng (trùng Bộ màu của ZUS), cái nào xung đột thì bỏ qua. Nguyên tắc anh chốt: giữ đúng bộ code ZUS chuẩn, chỉ cắm thêm, không để Zalo lag.
- Bản này CHỈ DÒ, không đổi hành vi: (1) kiểm tra tồn tại + mã hoá kiểu của các cửa phía ZolaRK trên Zalo 26.11 — UndoChatProcessor.updateUndoMessageContent: (cửa viết-lại chính), ALFileTableItemCell.deleteFileForChat:, BaseChatTVC.provider:didUndoItem:replaceByNewItem:, ALChatTableItemCell.displayTalkTableItem:shouldRetryDownload:, kèm sự hiện diện của thuộc tính messageId/originTextRecallMsg trên chuỗi lớp cha của ChatEntity; (2) dump ENTITY: với 4 lần cất kho đầu mỗi phiên, dump entity đi cùng item (item.chatEntity) ở ĐẦU ZUSVaultCapture — TRƯỚC bước khử trùng — gồm các trường đích danh (messageId, message, originTextRecallMsg, mediatype, mediaId, threadId, groupId, fromUid, senderId), ivar _isRecallDelByMySelf và dump sâu toàn chuỗi lớp cha của entity; (3) log kết quả cất: 12 lần cất đầu mỗi phiên đều ghi kết quả (CẤT MỚI / TRÙNG kèm khoá / RỖNG) — bịt điểm mù đã nuốt mất lần thu hồi ở chat Hạnh trong log 1.4.24 (117 lần cất đều thoát im lặng ở nhánh trùng).
- Cách thử: cài bản này (thay cho 1.4.24), mở Zalo dùng bình thường, vào một đoạn chat nhắn một tin dễ nhận diện rồi tự thu hồi (làm thêm ở một nhóm càng tốt), rồi gửi ZUS.log — log trả lời cả ba câu: các cửa gộp có tồn tại không, entity chứa trường gì, và lần cất của anh kết thúc ở nhánh nào.
- Nền tảng: bộ 1.4.24 — ngoài vùng dò mới (hàm dò cửa + dump entity + 3 dòng log kết quả cất) và các file phiên bản/mô tả, mọi cơ chế giữ nguyên từng byte.

## Cập nhật 1.4.24

- SỬA LỖI VĂNG của 1.4.23: bản 1.4.23 làm Zalo văng EXC_BAD_ACCESS khoảng 7 giây sau mỗi lần mở, 2 phiên liên tiếp (bằng chứng: log ZUS 2026-12-02 13:18/13:19 + file .ips Zalo-2026-12-02-132003.ips, ngăn xếp lúc văng: ZUS.dylib → -[__NSDictionaryM setObject:forKeyedSubscript:] → objc_msgSend trên luồng GroupChatProcessor).
- Nguyên nhân: lệnh cất parser (phục vụ dump sâu của kho) trong móc chung ZUSGenericHook chạy cho MỌI cửa thu hồi bị chặn và coi tham số đầu tiên là đối tượng. Cửa ChatEntity.preprocessMessageUndo có 0 tham số (mã hoá v16@0:8) — tham số ở đó là rác thanh ghi; cất rác vào từ điển khiến từ điển gửi retain vào địa chỉ rác và văng. Cả 2 phiên log đều dừng ngay sau dòng "lần đầu được gọi: ChatGroupEntity.preprocessMessageUndo" mà không có dòng ĐÃ CHẶN theo sau; đối chứng: 1.4.21 chặn cửa này 160 lần trong buổi sáng cùng ngày mà không sao (chưa có lệnh cất).
- Cách sửa: chỉ cất parser khi selector đúng là updateUndoWithParser: — cửa duy nhất có parser thật (mã hoá v24@0:8@16, 1 tham số đối tượng, đã kiểm chứng từ log cài móc). Mọi cửa thu hồi khác không bao giờ bị đụng vào tham số. Bài học (gốc từ vụ 1.0.4): tham số của móc chung có thể là số thô hoặc rác — chỉ được dùng như đối tượng khi mã hoá của cửa chứng minh điều đó.
- Nền tảng: bộ 1.4.23 — dump sâu kho thu hồi và 5 móc socket giữ nguyên; diff chỉ đúng điểm cất parser ở móc chung + các file phiên bản/mô tả.

## Cập nhật 1.4.23

- BẢN DÒ KHO THU HỒI: Kho tin đã thu hồi hiện vẫn không hiện được tên người gửi/tên nhóm — soi log 1.4.18 (2026-12-02) kết luận máy trích xuất chỉ nhìn thuộc tính của lớp lá (MessageTableItem chỉ khai đúng 1 thuộc tính), dữ kiện định danh nằm ở lớp cha của đối tượng tin hoặc trong đối tượng parser của lệnh thu hồi mà bản hiện tại chưa soi tới.
- Bản này bổ sung DUMP SÂU chỉ-ghi-log: với 3 tin thu hồi MỚI đầu tiên mỗi phiên (chung ngân sách với dump cấu trúc 1.4.6, đặt sau bước khử trùng nên vòng đồng bộ lại tin cũ không đốt lượt), ZUS ghi vào log (tiền tố "kho dump sâu") toàn bộ chuỗi lớp cha của đối tượng tin — từng tầng: thuộc tính, ivar, giá trị ivar kiểu đối tượng, giá trị các thuộc tính dạng định danh — kèm chuỗi lớp cha của đối tượng parser (móc chung ZUSGenericHook cất cặp item→parser khi chặn cửa thu hồi, ZUSVaultCapture lấy ra dùng ngay trong cùng lượt gọi). Không thay đổi hành vi chặn/cất kho.
- Cách thử có đáp án sẵn: cài bản này, đợi khoảng một phút cho Zalo ổn định sau khi mở, vào một nhóm bất kỳ nhắn một tin dễ nhận diện rồi tự thu hồi (làm thêm một lần ở chat 1-1 càng tốt), rồi gửi ZUS.log — đối chiếu mã tài khoản của chính mình và mã nhóm trong dump là xác định được trường nào chứa người gửi/đoạn chat.
- Nền tảng: bộ 1.4.22 — kèm nguyên bản vá mở app chậm (gỡ hai lưới quét rộng, móc thẳng 5 hàm tầng socket). Ngoài vùng kho + móc chung (thêm một lệnh cất parser khi chặn cửa thu hồi), mọi cơ chế giữ nguyên.

## Cập nhật 1.4.22

- BẢN VÁ MỞ APP CHẬM: gỡ sạch hai lưới dò diện rộng của 1.4.20 (presence) và 1.4.21 (cửa gửi). Log máy thật 2026-12-02 đo được 4 lượt quét của chúng kết thúc ở giây 9/14/25/30 sau khi mở Zalo — quét toàn bộ lớp trên luồng giao diện làm app đơ mấy chục giây, mở đoạn chat cũng phải xếp hàng; móc của lưới gửi còn dính vào đường ghi log nội bộ của Zalo. Bản này không còn lượt quét nào.
- Thay bằng 5 móc log-only ĐÍCH DANH vào tầng socket — các nghi phạm mà danh sách ứng viên của lưới gửi đã lộ: UXSocket.sendElement:, UXSocket.sendAuthElement:, UXAsyncSocket.resendChatElement:, ZWebSocket.sendReq:completionBlock:, HttpSendMsgManager.SendMsg: (đường HTTP dự phòng, giữ để đối chứng). Móc đích danh lắp ngay lập tức như 45 cửa thường, vẫn chỉ ghi log "dò socket:", cho qua nguyên vẹn — vụ săn cửa gửi cho tính năng đếm ngược đi tiếp mà không tốn hiệu năng.
- Kết quả hai đợt dò trước (từ log 1.4.21): sửa nút mắt 1.4.19 đã chạy thật trên máy (tự cứu vị trí kẹt + nút đặt lại trong bảng); lưới online không thấy đường báo hiện diện ở tầng tên hàm (khả năng nằm trong nhân CommCore/kênh socket); lưới gửi bị nhiễu ăn trần nhưng lộ được tầng socket ở trên.
- Nền tảng: bộ 1.4.21 — ngoài việc gỡ hai lưới + thêm vùng móc socket, mọi cơ chế giữ nguyên từng byte.

## Cập nhật 1.4.21

- Thêm bản DÒ CỬA GỬI TIN (chỉ ghi log, không giữ/chặn tin nào): lưới dò đường gửi tin cùng khuôn lưới presence 1.4.20 và lưới gọi 1.4.5 — quét image Zalo, liệt kê các hàm khả nghi là đường gửi (send message/text/sticker/photo... và mọi hàm chứa "send" trong các lớp chat/message/socket/coordinator), gắn móc log-only cho qua nguyên vẹn vào tối đa 48 hàm có chữ ký an toàn (mọi kiểu trả về an toàn, vì cửa gửi có thể trả về đối tượng tin vừa tạo). Mỗi lần chạy ghi kèm số thứ tự toàn cục + dạng tham số (hé tối đa 80 ký tự của tham số chuỗi) để dựng lại chuỗi chạm-nút-gửi → dịch vụ → socket và nhận diện hàm mang nội dung tin.
- Mục tiêu: tìm đúng cửa gửi để bản sau gắn tính năng "gửi đếm ngược" — ấn Gửi thì tin bị giữ, nút gửi hiện đếm ngược theo thời gian tự chọn (tối đa 1 phút), ấn lại nút trong lúc đếm là huỷ và chữ trả về ô nhập, hết giờ mới gửi thật. Khuôn cổng giữ đã chứng minh ở xác nhận cuộc gọi.
- Cách test: cài, nhắn vài tin chữ như bình thường (thử thêm 1 sticker/ảnh nếu tiện), rồi gửi ZUS.log — một file log phục vụ cả hai đợt dò (dòng "dò online:" cho trạng thái online, dòng "dò gửi:" cho cửa gửi tin).
- Nền tảng: bộ 1.4.20 — ngoài vùng dò mới, mọi cơ chế giữ nguyên từng byte (kể cả lưới dò presence và bản sửa nút mắt 1.4.19).

## Cập nhật 1.4.20

- Bản DÒ trạng thái online (chỉ ghi log, không chặn, không đổi hành vi): lưới dò presence nhân bản khuôn lưới gọi 1.4.5 — quét các lớp thuộc image Zalo, liệt kê các hàm khả nghi về hiện diện (presence / online / heartbeat / last active...), gắn móc log-only cho qua nguyên vẹn vào các hàm trả void có chữ ký an toàn (trần 40 móc, mỗi hàm ghi 3 lần chạy đầu kèm dạng tham số), cộng hai mốc vòng đời app (về foreground / sắp về nền) để đối chiếu nhịp báo.
- Mục tiêu: ra bản đồ đường BÁO HIỆN DIỆN ĐI của Zalo, để bản sau chặn một chiều — người khác thấy bạn ngoại tuyến / "hoạt động X giờ trước" đứng yên, bạn vẫn thấy trạng thái online của mọi người bình thường (điều công tắc trong Cài đặt của Zalo không làm được, vì tắt là mù cả hai chiều).
- Cách test: cài, dùng Zalo bình thường (mở app, đọc tin, thoát ra vào lại vài lần, để máy yên một lúc), rồi gửi ZUS.log.
- Nền tảng: bộ 1.4.19 — ngoài vùng dò mới, mọi cơ chế giữ nguyên từng byte.

## Cập nhật 1.4.19

- Sửa nút mắt chui vùng chết: bản 1.4.18 kẹp nút theo mép khung chat nên kéo lên sát đỉnh là nút nấp sau thanh tiêu đề — không thấy, không kéo lại được (máy anh dính đúng lỗi này, vị trí đã lưu y=0.032). Nay cả lúc kéo lẫn lúc khôi phục vị trí đều kẹp theo vùng an toàn: dưới thanh tiêu đề, trên thanh nhập.
- Vị trí đã lưu từ bản cũ nếu nằm ngoài vùng an toàn thì tự kéo về chỗ thấy được ngay khi mở đoạn chat (có ghi log) — khỏi xoá tay trong Filza.
- Thêm dòng "Đặt lại vị trí nút mắt" ở mục Trong Zalo trong bảng: xoá vị trí đã lưu, nút về góc dưới phải mặc định; nút đang hiện thì dời về ngay.
- Nền tảng: bộ code hoàn chỉnh 1.4.18 — ngoài vùng nút mắt, mọi cơ chế giữ nguyên từng byte.

## Cập nhật 1.4.18

- Nút mở bảng trong màn hình chat: hình mới — con mắt tím vũ trụ (thay bản cũ cắt từ logo, bị dính một mảnh chữ trắng).
- Nút kéo thả được: chạm nhẹ vẫn mở bảng; kéo thật (qua ngưỡng) thì di chuyển tự do trong khung chat (có chặn mép), thả ra tự dính mép trái/phải gần nhất và nhớ vị trí cho mọi đoạn chat.
- Nền tảng: bộ code chuẩn 1.4.17 — ngoài vùng nút trong chat, mọi cơ chế giữ nguyên.

## Tương thích & hiệu quả thật

- **Máy dùng được**: iPhone XR/XS → iPhone 14 Pro Max (chip A12–A16, jailbreak
  Dopamine); iPhone 6s → iPhone X (chip A9–A11, jailbreak palera1n).
- **iOS**: 15.1 trở lên (Zalo bản mới yêu cầu iOS 15.1+); trần theo loại
  jailbreak — Dopamine tới 16.6.1 tuỳ dòng máy (A15/A16 tới 16.5.x), palera1n
  tới 17.x. iPhone 15 trở lên (chip A17+) chưa có jailbreak nên chưa dùng được.
- **Hiệu quả thật theo loại jailbreak** (cả ba scheme dùng chung một bộ code,
  chỉ khác nhau ở mức đã kiểm chứng):
  - **Rootless (Dopamine): ~95% — ĐÃ TEST MÁY THẬT** trên iPhone 12 Pro /
    iOS 16.3.1 / Zalo 26.11.02.1: toàn bộ chức năng riêng tư cốt lõi (45 cửa
    chặn, kho thu hồi, khoá Face ID, xác nhận trước khi gọi, bộ màu, sao lưu)
    đều có bằng chứng máy thật. Phần chưa trọn: chặn cuộc gọi đến theo từng
    số (cửa chưa từng bắt được trên máy thật), chặn quảng cáo + cảnh báo
    link (đang ở mức dò).
  - **Roothide: dự kiến ~90%** — cùng nền rootless, chỉ khác cách giấu
    jailbreak; chưa có máy test riêng.
  - **Rootful (palera1n, iOS 15+): dự kiến ~80%** — cùng bộ code, đường dẫn
    hệ thống cổ điển; chưa test máy thật.
  - **iOS 12–14: 0% — KHÔNG hỗ trợ**: Zalo trên các iOS này là thế hệ cũ
    (ví dụ 25.03.02), toàn bộ điểm móc khác hẳn bản hiện tại.

## Tính năng

- **Chặn "đã xem"**: đọc tin thoải mái, đoạn chat vẫn in đậm, bên kia không
  thấy "đã xem". Trả lời lại thì seen bình thường. Áp dụng mọi người + nhóm.
- **Chặn "đã nhận"** (công tắc riêng, mặc định bật như 1.0.6): bên kia chỉ
  thấy "đã gửi". Lần gọi nào mang cờ đã-xem vẫn bị chặn theo nhóm đã-xem.
- **Tắt "đang nhập..."** khi gõ trong đoạn chat.
- **Chống thu hồi**: tin bị thu hồi vẫn hiện nguyên nội dung trên máy này
  (cả xoá-cho-mọi-người vì cùng đường "undo").
- **Ẩn "đã xem" Story** theo nhóm đã-xem.
- **Tải Story về máy** (mặc định tắt): Zalo tự hiện nút lưu Story của chính nó.
- **Giữ màn hình sáng** khi dùng Zalo (mặc định tắt).
- **Màn chắn riêng tư** (mặc định tắt): phủ mờ Zalo khi thoát ra đa nhiệm,
  ảnh chụp màn hình đa nhiệm không lộ nội dung.
- **Backup danh bạ Zalo**: xuất ZUS-Contacts.json / .csv / .vcf vào thư mục
  Documents của Zalo (tên, mã Zalo, số điện thoại khi Zalo có, avatar).
- **Restore danh bạ**: đối chiếu bản sao lưu với danh bạ hiện tại, liệt kê
  người đã mất, chạm để mở trang Zalo của họ (có số) hoặc chép mã Zalo.
- **Hồ sơ ZUS**: xuất/nhập toàn bộ công tắc ra file ZUS-Profile.json.
- **Cảnh báo khi Zalo đổi phiên bản**: ghi log để đối chiếu lại cửa móc.

## Cài đặt — hai nơi, một kho

- Trong Zalo: **ấn giữ thanh tab dưới đáy** (bất kỳ tab nào, ~0,5 giây) mở
  bảng công tắc + mục Danh bạ & hồ sơ + xem trạng thái dò; nút tròn **ZUS**
  ở màn hình chat vẫn còn làm lối vào dự phòng. (1.1.1)
- **1.3.2 — sửa đường mở bảng + chặn cuộc gọi đúng selector (theo
  ZUS.log 1.3.1)**: (1) log 1.3.1 cho thấy ấn-giữ đã gắn thành công mà
  bảng không hiện, trong khi handler cũ không ghi log khi chạy nên
  không khoanh được bước tịt — bản này gom cả hai đường mở bảng (ấn-giữ
  tab + nút trong chat) về một hàm trình bày chung: ghi log từng bước
  (đã nhận ấn giữ → VC tìm được → đã gọi hiện bảng → bảng xác nhận đã
  nạp giao diện), VC theo responder không dùng được thì dự phòng hiện
  từ VC trên cùng của cửa sổ chính; (2) chặn cuộc gọi móc đúng
  executeActionWithItem:context: — hàm duy nhất của
  RMIncomingAlertAction theo dump của 1.3.1 (selector dài của log ứng
  viên 1.0.3 là của lớp khác) — kèm dump cấu trúc item/context 3 lần
  đầu để trích mã đoạn chat, chặn theo từng người bằng từ điển
  callBlock như thiết kế cũ. 45 cửa chặn cốt lõi giữ nguyên từng dòng.
- **1.3.1 — sửa theo ZUS.log của 1.3.0 (chỉ sửa đúng lỗi log ghi
  nhận)**: sao lưu tin nhắn đọc thẳng bảng ChatContent trong
  chat_dbs/*.db (1.3.0 chọn nhầm bảng chỉ mục tìm kiếm FTS); sao lưu
  cuộc gọi rà tên bảng trên toàn bộ container thay vì 6 file lớn nhất;
  chặn cuộc gọi liệt kê mọi lớp trùng tên RMIncomingAlertAction + dump
  danh sách hàm thật (bản Zalo này lớp đó không có executeAction như
  log ứng viên 1.0.3); xác nhận gọi + dò ảnh gốc + emoji chỉ xét lớp
  thuộc image Zalo (1.3.0 bị lớp hệ thống Apple ngập) và nhận thêm
  dạng móc 4 tham số của makeCall; chặn quảng cáo đi từ cửa sổ chính,
  nhận cả UICollectionView + móc kích thước ô; cảnh báo link tìm lớp
  theo tên cuối (lớp Swift có tiền tố module) + census lớp *Link*;
  kho thu hồi dùng khoá chống trùng đã bỏ phần query ký tên của URL;
  thêm vòng dò đường lật trạng thái thu hồi (census hàm undo/recall +
  thử ép getter undo) — vì log cả ngày cho thấy 4/7 cửa thu hồi chặn
  thật mà bong bóng vẫn lật, 3 cửa còn lại không bao giờ cháy. 45 cửa
  chặn cốt lõi giữ nguyên từng dòng như 1.2.2.
- **1.3.0 — vòng tính năng lớn (15 món anh chốt)**: bảng ZUS giao diện
  mới (thẻ bo góc InsetGrouped, icon cho 4 tab, mục Tổng quan ở đầu tab
  Chặn); lọc nhiễu kho thu hồi (chỉ cất từ ô tin + chống cất trùng —
  bản 1.1.7 từng cất 1.255 mục rác); theo dõi thay đổi bạn bè qua mỗi
  lần sao lưu danh bạ; sao lưu tin nhắn + lịch sử cuộc gọi (đọc kho dữ
  liệu của Zalo ở chế độ chỉ-đọc trên bản sao) và nút Backup toàn bộ
  dữ liệu; ẩn tab Khám phá / Nhật ký dạng công tắc riêng (mặc định
  KHÔNG ẩn); xác nhận trước khi gọi; lưu ảnh đại diện / ảnh bìa của
  đoạn chat; chặn quảng cáo vòng 2 (móc delegate/dataSource thật của
  danh sách chat, thu chiều cao ô quảng cáo về 0); chặn cuộc gọi theo
  từng người — 3 trạng thái Tắt / Im lặng (bên kia vẫn nghe đổ chuông,
  máy mình không hiện) / Máy bận; ấn-giữ tải media ở màn hình Nhật ký;
  gửi ảnh chất lượng gốc, thêm emoji react và cảnh báo link ở mức
  dò + thử (mọi điểm dò đều ghi ZUS.log chi tiết để chốt tiếp theo log
  máy thật). 45 cửa chặn cốt lõi giữ nguyên từng dòng như 1.2.2.
- **1.2.2 — sửa lỗi key hợp lệ bị báo "chưa đúng"**: hàm kiểm tra
  của iOS (SecKeyVerifySignature, thuật toán X962) đòi chữ ký ở dạng
  DER/X9.62 trong khi key lưu dạng raw r||s — 1.2.0–1.2.1 đưa thẳng
  raw vào nên key thật cũng bị từ chối. Nay tweak tự chuyển raw→DER
  trước khi kiểm (đã kiểm chứng với key thật + 50 key ngẫu nhiên);
  toàn bộ key đã phát hành giữ nguyên giá trị, không phải sinh lại.
  Kèm sửa popup kích hoạt bị bàn phím che nửa dưới: bàn phím hiện
  lên thì thẻ popup tự nâng lên đủ tầm nhìn để dán key, hạ xuống
  thì về giữa (anh chụp phát hiện ở 1.2.1).
- **1.2.1 — chuyển sang BẢN DÙNG THẬT (anh chốt)**: bỏ hẳn dùng
  thử 3 ngày của 1.2.0. Chưa nhập key hợp lệ thì KHÔNG chức năng nào
  hoạt động; trang ZUS trong Cài đặt iOS cũng khoá theo (hiện trang
  RootLocked "Chưa kích hoạt" — tweak ghi đệm trạng thái vào file
  chung cho trang Cài đặt đọc). Popup kích hoạt CHỈ hiện
  khi mở bảng ZUS (vào Zalo hoàn toàn bình thường, không popup).
- **1.2.0 — hệ thống bản quyền**: dùng thử 3 ngày từ lần chạy đầu
  (mốc lưu 3 nơi gồm Keychain, chống vặn ngược đồng hồ, gỡ/cài lại
  không reset được). Hết hạn: popup kích hoạt hiện 1 lần mỗi lần mở
  Zalo (nút OK/Huỷ, tự đóng sau 30 giây, tạm dừng đếm khi đang nhập),
  bảng ZUS bị phủ mờ — chỉ các chức năng ZUS tự tắt, Zalo dùng bình
  thường. Key kích hoạt có chữ ký số ECDSA P-256 (key chủ vĩnh viễn,
  key phụ 3 ngày từ lúc kích hoạt, key theo mã máy), xem trạng thái và
  mã máy ở tab Thông tin → Bản quyền.
- **1.1.9 — đổi mô tả gói**: mô tả trong Sileo viết lại đầy đủ, dễ
  hiểu, ghi rõ "Phát triển bởi Anh Đặng" (kèm đổi Author/Maintainer).
  Không đổi tính năng so với 1.1.8.
- **1.1.8 — sửa nút phân đoạn**: nút Chung/Bật/Tắt ở mục cài riêng
  theo đoạn chat bị trắng hoá, không phân biệt được đang chọn nút nào.
  Nay nút đang chọn nhuộm xanh đặc chữ trắng, nút chưa chọn xám nhạt
  chữ đậm màu chữ. Chỉ sửa hiển thị này.
- **1.1.7 — sửa giao diện + tính năng mới**: theme viết lại kiểu
  ZaloZen (xanh chỉ là điểm nhấn, tách màu ô khỏi màu thanh, nhuộm cả
  chữ header/footer); icon Cài đặt thành huy hiệu tròn nhỏ; nút trong
  Zalo hiện đúng logo con mắt (ép nguyên bản, hết bị nhuộm thành chấm
  xanh). Mới: kho tin đã thu hồi; ấn giữ tin trong chat để tải video
  (chọn chất lượng theo link trích được), tải ảnh gốc, dịch tin nhắn;
  dò quảng cáo trong danh sách chat (mức dò — chỉ mặt qua log, chưa
  giấu). Ấn-giữ/dò quảng cáo đều là vòng dò: log ghi bản đồ lớp ô và
  model để hiệu chỉnh vòng sau.
- **1.1.6 — sửa khung bảng ZUS**: thanh tab của bảng bị chui dưới tai
  thỏ/thanh trạng thái trên máy 12 Pro (ghim khung từ y=0). Neo lại theo
  vùng an toàn + tắt tiêu đề lớn của thanh điều hướng. Chỉ sửa khung,
  không đổi tính năng.
- **1.1.5 — bản gộp theo ý anh**: icon Cài đặt thu lại bằng icon khác;
  nút trong chat đổi chữ ZUS thành icon con mắt; sao lưu danh bạ mang
  ngày-giờ, hiện đường dẫn + nút Chia sẻ, khôi phục có danh sách chọn bản;
  bảng ZUS chia 4 tab (Chặn / Dữ liệu / Giao diện / Thông tin) và nhuộm
  màu được (3 bộ sẵn + tự chọn từng phần); chặn theo giờ (mặc định TẮT,
  anh chủ động đặt mới chạy); cài riêng theo đoạn chat (Chung/Bật/Tắt),
  khoá đoạn chat tại chỗ bằng Face ID, nhật ký chặn theo đoạn chat;
  cảnh báo link đáng ngờ (mức dò). Ba món theo đoạn chat dùng chung chìa
  khoá trích mã đoạn chat từ màn hình chat — log sẽ cho biết trúng chưa.
- **1.1.4 — chữa trích xuất danh bạ**: log 1.1.3 cho thấy bắt thực thể +
  cloneFriendList đã chạy (266 bạn, lớp BuddyEntity) nhưng tên trường của
  BuddyEntity là chữ thường (displayname, zaloid, userid, avatarurl,
  contactname, mobile) trong khi danh sách khoá cũ dùng camelCase nên
  trích ra toàn rỗng và sao lưu ghi 0 bạn. Đổi danh sách khoá theo đúng
  dump. Bump version lần này rà đủ cả prefs/Resources/Info.plist và
  workflow trong cây (hai chỗ từng sót ở 1.1.3).
- **1.1.3 — hợp nhất kho cài đặt qua container + danh bạ vòng 3**: trang Cài
  đặt tự tìm file domain trong container của Zalo và đọc/ghi thẳng vào đó
  (hai điểm ghi đè chuẩn của PSListController), soi gương sang kho toàn cục
  và bắn thông báo để tweak nạp lại ngay; phía tweak cũng ưu tiên đọc/ghi
  file ngay trong container của mình (đường /var/mobile bị sandbox chặn —
  log 1.1.2 đã chứng minh). Danh bạ: móc các hàm init của FriendFlowManager
  và MSDataCoordinator để bắt thực thể ngay khi Zalo tạo ra, dump thuộc
  tính của coordinator, thêm các selector trả danh sách mà bản đồ đã lộ
  (copySortedFriendsArray, copyNonBlockedFriendsDictionary...). Bổ sung
  cùng bản: móc riêng đúng kiểu cho cửa seenTime của InboxDataManager —
  cửa duy nhất bị cổng an toàn từ chối ở mọi bản trước vì tham số double,
  nghi phạm của lỗi "đang mở chat, tin mới tới thì bị seen"; chặn khi nhóm
  đã-xem bật và lần gọi mang seenTime > 0, 10 lần gọi đầu ghi lại giá trị
  để đối chiếu.
- **1.1.2 — chữa lỗi hai kho cài đặt**: tweak đọc/ghi thẳng file prefs chung
  `/var/mobile/Library/Preferences/com.anhdang.zalounseen.plist` (đọc file
  trước, ghi cả hai kho) nên gạt trong Zalo và trong Cài đặt của máy từ nay
  là MỘT. Nút ZUS + ấn giữ thanh tab luôn hiện kể cả khi công tắc tổng tắt
  (chúng là lối vào cài đặt) — lỡ tắt ở đâu cũng mở lại ngay tại đó.
- Sao lưu danh bạ vòng 2 (1.1.1): bám thẳng `FriendFlowManager.cloneFriendList`
  — nguồn log 1.1.0 đã chỉ — qua `ChatDataManager.friendFlowManager`.
- Trong Cài đặt của máy: mục **ZUS** (có icon) với cùng các công tắc.
Hai nơi ghi cùng một kho cài đặt, gạt ở đâu là ăn ngay ở đó. Tweak còn nạp
lại cài đặt mỗi khi mở đoạn chat và ghi log mỗi lần cài đặt thay đổi.

## Log

File `ZUS.log` trong Documents của Zalo (Filza → Apps → Zalo → Documents).
Mọi lần chặn, lần đổi cài đặt, mốc nạp và kết quả dò danh bạ đều ghi vào đó.

## Cấu trúc gói

- `tweak/` — dylib ZUS chích vào Zalo (filter vn.com.vng.zingalo), danh sách
  trắng 45 cửa móc cố định (không quét theo mẫu), cổng kiểm tra kiểu dữ liệu
  cho từng cửa, hàm thay thế không giữ tham số (bài học văng 1.0.4).
- `prefs/` — gói Cài đặt ZUSPrefs (chỉ link UIKit + dynamic_lookup).
- `layout/` — mục PreferenceLoader (isController = true, icon ZUSIcon.png).

## Chưa làm (để vòng riêng, theo quy tắc "chưa chắc thì khỏi")

Chỉnh riêng từng hội thoại; khoá đoạn chat bằng Face ID; ẩn trạng thái đang
hoạt động (chưa có cửa); gửi ảnh gốc; tải media hàng loạt; gán nhãn bạn bè;
ẩn avatar/tên/tin cuối và ẩn tab (nhóm giao diện); chặn quảng cáo; chạm 2 lần
sao chép; kho lưu tin nhắn; dịch trong chat; cảnh báo link lạ; lên lịch gửi
tin; ghi âm cuộc gọi; phát nền khi tắt màn hình.
