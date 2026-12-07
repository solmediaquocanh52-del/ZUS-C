// ZUS 1.4.61 — đọc tin nhắn Zalo mà bên kia không thấy "đã xem", tắt "đang nhập...".
//
//
// 1.4.61 — PHÁP CHỨNG CỬA THAY THẾ
// ITEM (CHỈ GHI LOG — KHÔNG ĐỔI HÀNH
// VI): log máy thật của 1.4.60
// (ZUS18, phiên 12:40, tự thu hồi
// 12:42:57 mã 8569602033932) chốt
// chuỗi cửa chạy thông lần nữa (giữ
// tin ngay tại cửa thu hồi, cửa ghi
// DB nhả theo phán quyết + ghi sổ
// hai mã, lượt gắn huy hiệu có chạy
// cho một tin cũ) nhưng tin vẫn biến
// mất: khâu giữ MỚI ở cửa parser
// chạy 0 lần cả phiên — sau thu hồi
// item không quay lại cửa parser
// trong trạng thái đã thu hồi, nên
// giả thuyết "mọi lần dựng lại đều
// qua cửa parser" đã chết; Zalo dựng
// lại item hiển thị từ hàng dữ liệu
// qua một đường khác, và lưới hiển
// thị (khâu khôi phục C) im lặng tới
// phiên thứ ba liên tiếp. Điểm dựng
// lại duy nhất chưa từng kiểm chứng:
// cửa thay thế item của provider
// (BaseChatTVC.provider:didUndoItem:
// replaceByNewItem:) — móc viết-lại
// đã gắn ở đây từ 1.4.26, thân móc
// hiện chỉ nuốt undo hiển thị cho
// media đã ghi sổ, còn lại cho gốc
// chạy, và chưa bao giờ ghi một lần
// chạy. Bản này CHỈ THÊM HAI KHÂU
// GHI LOG, không đổi bất kỳ hành vi
// nào: (1) pháp chứng cửa thay thế —
// mỗi lần cửa chạy, ghi mã + trạng
// thái chữ của item cũ và item mới,
// cờ đã thu hồi/xoá của item mới,
// bản sao theo mã item mới có trong
// tầm tay hay không (kho riêng → kho
// thu hồi) và chữ item mới có bằng
// bản sao không; (2) pháp chứng im
// lặng phía hiển thị — tin chữ có mã
// trong sổ huy hiệu mà sau cả hai
// khâu hiển thị vẫn không có viên đỏ
// trên ô thì ghi một dòng mỗi mã mỗi
// phiên kèm trạng thái chữ entity +
// có bản sao hay không. Mọi cơ chế
// giữ/nhả/hiển thị của 1.4.60 giữ
// nguyên từng dòng; media giữ
// nguyên. Kết quả pháp chứng quyết
// định vòng sau có xây ở cửa thay
// thế hay không.
// 1.4.60 — CƠ CHẾ C TIN CHỮ: GIỮ TIN
// THÊM Ở CỬA PARSER + LƯỢT GẮN HUY
// HIỆU CHO TIN ĐÃ GIỮ + GHI SỔ HAI
// MÃ Ở CỬA GHI DB (giữ nguyên bộ
// code hoàn chỉnh của 1.4.59 ngoài
// đúng ba điểm dưới đây): log máy
// thật của 1.4.59 (ZUS17) chốt chuỗi
// cơ chế đã chạy thông — giữ tin
// ngay tại cửa thu hồi có log, cửa
// ghi DB nhả theo phán quyết chuyển
// tay — nhưng tin vẫn biến mất khỏi
// màn hình: dữ liệu đã ghi thu hồi
// thật nên Zalo dựng lại item từ
// hàng dữ liệu ngay sau thu hồi,
// đè mất entity mà cửa viết-lại vừa
// vá, còn khâu hiển thị (lưới đỡ của
// ca này) im lặng hoàn toàn. Bản
// này: (1) giữ tin thêm ở CỬA
// PARSER — ngay sau khi cửa parser
// tin chữ (MessageTableItem.
// updateUndoWithParser:) chạy gốc
// xong, nếu item đang ở trạng thái
// thu hồi mà kho riêng/kho thu hồi
// có bản sao theo mã phía item thật
// thì ghi ngay bản sao vào entity
// của item: mọi lần dựng lại tin
// (thu hồi trực tiếp lẫn mở app
// lại) đều đi qua cửa này nên bản
// giữ được áp lại mỗi lần. (2) Lượt
// gắn huy hiệu riêng ở khâu hiển
// thị: tin có mã trong sổ + chữ
// entity đang bằng đúng bản sao đã
// cất thì gắn viên đỏ "Đã thu hồi"
// (trước đây mọi nhánh gắn huy hiệu
// đều chờ chữ là dòng thu hồi nên
// tin đã giữ tại cửa không bao giờ
// được gắn). (3) Cửa ghi DB khi nhả
// theo phán quyết thì ghi sổ theo
// CẢ HAI mã số nó nhận (tham số
// mang tên undoGlobalId hoá ra
// chứa mã client — log ZUS17 ghi
// 1796608490417 trong khi mã thật
// của tin là 8569610641155). Media
// giữ nguyên cơ chế cũ; mọi tính
// năng khác giữ nguyên 1.4.59.
// 1.4.59 — CƠ CHẾ C TIN CHỮ: GIỮ TIN
// NGAY TẠI CỬA THU HỒI + PHÁN QUYẾT
// CHUYỂN TAY CHO CỬA GHI DB (giữ
// nguyên bộ code hoàn chỉnh của
// 1.4.58 ngoài đúng hai điểm dưới
// đây): log máy thật của 1.4.58
// (ZUS16, phiên 08:15, hai lần tự
// thu hồi 08:15:54 + 08:16:17) chốt
// cả hai khâu của cơ chế C đều
// không tới đích: (1) cửa ghi DB
// vẫn chặn — nhưng log đánh giá
// mới đã kết án được đúng chốt:
// "kết quả=chặn, lý do=entity là
// media" cho đúng sự kiện cửa
// viết-lại báo media=0 (tin chữ):
// cửa ghi DB tự phân loại entity ở
// trạng thái SAU thu hồi (đã bị
// lệnh thu hồi biến đổi) nên đọc
// sai; (2) khâu hiện bản sao ở
// lượt hiển thị chạy 0 lần trên
// trạng thái sống sau thu hồi
// (phiên không có lần mở lại app
// nào sau thu hồi nên ca nạp-lạnh
// nó nhắm tới chưa từng diễn ra).
// Điểm sửa 1 — GIỮ TIN NGAY TẠI
// CỬA VIẾT-LẠI (tin chữ): chụp
// nội dung gốc từ entity TRƯỚC
// khi gọi gốc (theo đúng thứ tự
// nguồn cũ — không cần mã, nên ca
// mã rác của tin tự thu hồi hết
// đường gây lỗi), cho Zalo áp thu
// hồi thật, rồi GHI NGAY nội dung
// gốc trở lại entity trong bộ nhớ
// đúng khuôn ghi có điều kiện
// 1.4.35/1.4.55 (chỉ ghi khi chữ
// thật sự đổi, xoá mentionString/
// rtfString, set needUpdateSize
// khi đổi) — chính khâu giữ đã
// chứng minh từ 1.4.26. Không
// chụp được nội dung gốc thì
// không ghi gì cả. Điểm sửa 2 —
// PHÁN QUYẾT CHUYỂN TAY: cửa
// viết-lại đăng ký phán quyết
// chữ/media (kèm nội dung gốc
// của tin chữ) vào một sổ nhỏ
// khoá bằng con trỏ entity cho
// MỌI lần thu hồi; cửa ghi DB
// tra sổ TRƯỚC: trúng phán quyết
// tin chữ thì nhả, đồng thời cất
// kho riêng + ghi sổ huy hiệu
// theo mã thu hồi THẬT
// undoGlobalId của chính cửa đó;
// trúng phán quyết media thì giữ
// chặn; trượt thì đi đường tự
// phân loại của 1.4.58 như cũ
// (log đánh giá ghi rõ đi đường
// nào). Khâu hiển thị cơ chế C
// của 1.4.58 giữ nguyên làm
// đường nạp-lạnh (mở app lại:
// entity nạp từ dữ liệu là dòng
// thu hồi, khâu đó ghi lại bản
// sao từ kho riêng/kho thu hồi).
// Media giữ nguyên cơ chế cũ
// từng dòng (kể cả cửa ghi DB
// cho media vẫn chặn); mọi thứ
// khác giữ nguyên 1.4.58.
// 1.4.58 — CƠ CHẾ C (LAI) CHO TIN CHỮ:
// THU HỒI THẬT TRONG DỮ LIỆU ZALO +
// HIỆN BẢN SAO BẰNG GHI VÀO ENTITY
// LÚC HIỂN THỊ (anh chốt cách C
// 2026-12-07 08:00–08:01; giữ nguyên
// bộ code hoàn chỉnh của 1.4.57 ngoài
// đúng hai điểm dưới đây): log máy
// thật của 1.4.57 (ZUS15, phiên
// 07:02) chốt CẢ HAI điểm sửa của
// 1.4.57 đều không kích hoạt: cửa
// ghi DB vẫn "ĐÃ CHẶN" lúc 07:03:07,
// không một dòng "nhả cửa ghi DB"
// nào trong phiên; khâu thay chữ
// trên nhãn bong bóng chạy 0 lần.
// (1) CỬA GHI DB: chẩn đoán từ code
// — cửa do ZUSHook5 phục vụ (bảng
// trắng argc=5, bộ phân phối chọn
// ZUSHook5; log lắp móc trên máy
// thật xác nhận đã móc), và cổng
// ngoài chắc chắn đã qua (cửa bị
// chặn qua đúng nhánh active ở cuối
// ZUSHook5; khâu nhả cửa parser
// cùng cổng đã chạy cùng phiên lúc
// 07:02:23) — nên nhánh nhả của
// 1.4.57 chết ở MỘT TRONG HAI chốt
// trong KHÔNG có log nào: phép so
// con trỏ self == (id)NSClassFrom-
// String(@"UndoChatProcessor"),
// hoặc nhánh entity (tham số 1
// rỗng / bộ phân loại trả media /
// lỗi bị @catch nuốt im lặng). Bản
// này viết lại nhánh nhả tại đúng
// ZUSHook5: khớp lớp nhận theo đúng
// bản chất HÀM CLASS (self là đối
// tượng Class — khớp khi bằng con
// trỏ HOẶC bằng tên lớp), giữ
// nguyên cổng + phân loại tin chữ
// bằng bộ phân loại của cửa viết-
// lại, và ĐÁNH GIÁ + GHI LOG MỘT
// LẦN mỗi phiên (kết quả + lý do)
// để log máy thật sau kết án được
// đúng chốt. (2) HIỂN THỊ: XOÁ hẳn
// khâu săn nhãn/thay chữ trên nhãn
// (hàm tìm nhãn bị gỡ) — thay bằng
// GHI BẢN SAO VÀO ENTITY trong bộ
// nhớ ngay tại lượt hiển thị, đúng
// kỷ luật ghi có điều kiện 1.4.35
// của cơ chế A đã chứng minh (chỉ
// ghi khi chữ thật sự đổi, xoá
// mentionString/rtfString, set
// needUpdateSize khi đổi): Zalo tự
// vẽ lại bong bóng từ entity nên
// cỡ bong bóng và định dạng do Zalo
// lo. Nguồn bản sao như 1.4.57 (kho
// riêng → kho thu hồi); trạng thái
// thu hồi nhận diện bằng dòng thu
// hồi trong entity HOẶC cờ
// isMessageUndoOrDelete trên item;
// ghi xong thì ghi sổ + gắn viên đỏ
// như 1.4.54. Ghi chỉ ở bộ nhớ: tắt
// tweak, Zalo nạp lại từ dữ liệu
// của nó là thấy đúng dòng thu hồi
// đã ghi thật. Media giữ nguyên cơ
// chế cũ từng dòng (kể cả cửa ghi
// DB cho media vẫn chặn); mọi thứ
// khác giữ nguyên 1.4.57.
// 1.4.57 — CƠ CHẾ B TIN CHỮ: HIỆN BẢN
// SAO TỪ KHO THU HỒI + NHẢ CỬA GHI DB
// (anh duyệt 2026-12-07 06:50 sau chẩn
// đoán từ log ZUS14; giữ nguyên bộ
// code hoàn chỉnh của 1.4.56 ngoài
// đúng hai điểm dưới đây): log máy
// thật của 1.4.56 chốt cả 3 lần thu
// hồi anh test (00:58:13, 00:58:35,
// 06:45:46) đều là TỰ thu hồi và đều
// ghi "id=không mã" ở cửa viết-lại —
// mã phía entity của tin tự thu hồi
// là mã rác, nên không bản sao nào
// được cất/ghi sổ dưới mã dùng được,
// cửa cho gốc chạy, và khâu hiển thị
// không có gì để hiện (0 lần "đã
// hiện bản sao"). Hai điểm sửa:
// (1) HIỆN BẢN SAO TỪ KHO: khâu hiển
// thị cơ chế B không còn phụ thuộc
// việc ghi sổ ở cửa — chữ entity đang
// là dòng thu hồi thì tra nội dung
// gốc theo thứ tự: kho riêng của lớp
// viết-lại trước, hụt thì đọc thẳng
// KHO THU HỒI bằng chính mã phía
// item (kho đã cất các tin đó từ
// trước dưới mã thật — log ZUS14:
// khoá id:8563888873843…); tra được
// thì thay chữ trên nhãn + gắn huy
// hiệu + ghi mã vào sổ ngay tại chỗ.
// Hàm đọc kho CHỈ ĐỌC (cùng đường
// đọc màn hình Kho thu hồi dùng),
// không đụng một dòng ghi/cất nào
// của kho. (2) NHẢ CỬA GHI DB: cửa
// UndoChatProcessor.updateDBUndo-
// WithChatEntity:undoGlobalId:undo-
// ClientId:fromSrc:completion: ở
// 1.4.56 vẫn bị chặn (log ZUS14 dòng
// 470047-470048) nên lệnh thu hồi
// không ghi xuống cơ sở dữ liệu của
// Zalo — bản này nhả đúng cửa đó
// cho riêng TIN CHỮ (phân loại bằng
// đúng bộ phân loại media của cửa
// viết-lại trên entity tham số 1;
// chữ ký đã kiểm chứng từ log lắp
// móc: enc=v56@0:8@16q24q32q40@?48,
// tham số 1 là @, tham số 2–4 là số
// nguyên không đụng, tham số 5 là
// block chuyển nguyên vẹn), để thu
// hồi ghi THẬT vào dữ liệu Zalo.
// Thu hồi MEDIA ở cửa ghi DB giữ
// chặn như cũ; cửa parser tin chữ
// đã nhả ở 1.4.56, khâu cất-bản-sao-
// rồi-gọi-gốc ở cửa viết-lại, và mọi
// thứ khác giữ nguyên 1.4.56 từng
// dòng. Tin đến thu hồi theo cơ chế
// B vẫn chưa có bằng chứng máy thật
// (cả 3 lần test của anh đều là tự
// thu hồi) — khâu tra kho dùng chung
// một đường cho cả hai chiều.
// 1.4.56 — CƠ CHẾ B CHO TIN CHỮ: THU
// HỒI THẬT TRONG DỮ LIỆU ZALO + HIỆN
// BẢN SAO ĐÃ CẤT Ở TẦNG VIEW (anh chốt
// cơ chế B 2026-12-07 00:39 — "làm tin
// chữ, media bỏ đi"; giữ nguyên bộ
// code hoàn chỉnh của 1.4.55 ngoài
// đúng ba điểm dưới đây): test tắt-
// tweak của anh trên 1.4.55 chốt cơ
// chế A (các bản ≤1.4.55) là GIẢ trạng
// thái thu hồi — cửa viết-lại nuốt
// lệnh thu hồi nên dữ liệu Zalo trên
// máy không bao giờ ghi nhận đã thu
// hồi, tắt tweak mở lại là tin hiện
// như chưa từng thu hồi; huy hiệu đỏ
// chỉ là nhãn tweak tự gắn. Bản này
// đổi cơ chế cho TIN CHỮ sang B:
// (1) Cửa viết-lại updateUndoMessage-
// Content: — nhánh tin chữ thay hẳn:
// bóc nội dung gốc theo đúng thứ tự
// nguồn cũ, mã hợp lệ thì CẤT BẢN SAO
// vào kho riêng + ghi mã vào sổ huy
// hiệu tin chữ, XONG LÀ GỌI GỐC luôn
// cho mọi tin chữ (kể cả tự thu hồi)
// để Zalo tự áp thu hồi thật; không
// vá entity, không xoá cache, không
// ghi sổ chống-lặp nữa. (2) NHẢ ĐÚNG
// MỘT CỬA PARSER: MessageTableItem.
// updateUndoWithParser: (đúng lớp, khi
// cơ chế B bật) không còn bị chặn —
// khâu cất parser/pháp chứng/cất kho
// chạy trước y như đường chặn, rồi
// gọi gốc; mọi cửa thu hồi khác và
// mọi lớp item khác (Photo/File/
// Video…) giữ nguyên quyết định chặn.
// (3) HIỆN BẢN SAO Ở TẦNG VIEW: móc
// hiển thị ô chat tra mã phía item
// trước (đúng chuỗi trích của kho),
// hụt thì phía entity; mã có trong
// sổ + có bản sao + chữ hiện tại của
// entity đang là dòng thu hồi thì
// thay CHỮ TRÊN NHÃN bong bóng bằng
// bản sao (chỉ view — không ghi
// entity, không ghi dữ liệu) và gắn
// huy hiệu đỏ bằng đúng hàm sẵn có.
// Hệ quả đúng định nghĩa B: tắt tweak
// (hoặc gỡ) mở lại — tin hiện đúng
// dòng thu hồi mặc định của Zalo như
// chưa từng có ZUS; bật tweak — thấy
// nội dung gốc + viên đỏ. MEDIA giữ
// nguyên cơ chế cũ từng dòng (anh đã
// bỏ media khỏi vòng này): sổ media,
// huy hiệu media, cửa provider và
// nhánh media của cửa viết-lại không
// đổi một dòng. Mọi thứ khác — đếm
// ngược, làm mờ danh sách, kho thu
// hồi + cất sớm, pháp chứng, logic
// các cửa còn lại — giữ nguyên
// 1.4.55. Giới hạn nói trước: cửa
// viết-lại không có tay nắm item nên
// tin nào bóc mã ở cửa ra rác ("0")
// thì không cất được bản sao — các
// tin đó thu hồi thật và hiện dòng
// mặc định của Zalo, không có bản
// sao để hiện; khâu tìm nhãn bong
// bóng bám theo nội dung dòng thu
// hồi trong cây con sâu ≤6 (bằng
// chứng dump 1.4.51: nhãn chữ chính
// không lộ khung tại thời điểm hiển
// thị) — không tìm thấy nhãn thì chỉ
// ghi log một lần, không thay gì.
// 1.4.55 — SỔ HUY HIỆU TIN CHỮ: CHẶN
// MÃ RÁC "0" + DỌN MÃ RÁC ĐÃ LƯU (anh
// duyệt 2026-12-06 23:29): log máy thật
// 1.4.54 (ZUS12, phiên 23:06:41) chốt
// huy hiệu đỏ dính lên MỌI tin — dòng
// ghi sổ ghi đúng mã "0" ("đã ghi sổ
// huy hiệu tin chữ 0", khôi phục cũng
// "id=0"): khâu bóc mã ở cửa thu hồi
// cho tin của chính anh sập về 0, mã
// rác lọt vào sổ bền RecalledTextIds
// .plist, và lúc hiển thị rất nhiều
// entity cũng bóc ra "0" nên tra sổ
// khớp khắp nơi. Tin đến khôi phục
// mang mã thật 13 số (8565753618831,
// 8566385844323), không sao; việc giữ
// nội dung khi thu hồi không phụ
// thuộc mã nên không tin nào mất. Bản
// này chỉ thêm CHỐT HỢP LỆ trong đúng
// ba hàm của sổ huy hiệu tin chữ (mã
// phải là chuỗi số dài ≥ 6 ký tự,
// không toàn số 0): ghi sổ — rác thì
// bỏ, không ghi đĩa; tra sổ — rác thì
// trả KHÔNG dù sổ có chứa; nạp sổ —
// quét bỏ mọi mã rác đã lỡ lưu, ghi
// lại file sạch và log "đã dọn <n> mã
// rác" một lần. Chuỗi trích mã dùng
// chung (bóc vỏ / entity / mã viết-
// lại), hàm huy hiệu, mọi đường media,
// logic khôi phục và toàn bộ phần còn
// lại giữ nguyên bộ code 1.4.54. Giới
// hạn nói trước: tin tự thu hồi nào
// bóc mã ra "0" thì nội dung vẫn được
// giữ nguyên nhưng tạm chưa có huy
// hiệu — muốn gắn cả những tin đó
// phải lấy mã từ phía item như kho
// đang dùng, để vòng sau nếu anh cần.
// 1.4.54 — TIN CHỮ ĐÃ THU HỒI MANG
// HUY HIỆU ĐỎ, BONG BÓNG SẠCH (anh
// duyệt 2026-12-06 22:52 — yêu cầu cứng
// lặp hai lần: tin đã thu hồi VẪN PHẢI
// HIỆN nội dung; huy hiệu là phần cộng
// thêm, không thay thế): máy thật
// 1.4.53 chốt chuỗi tự thu hồi đã khép
// (nội dung giữ nguyên) nhưng dấu thu
// hồi của tin chữ chỉ là thẻ chữ thường
// "[Tin nhắn đã bị thu hồi]" nối trong
// bong bóng, trong khi huy hiệu đỏ
// "Đã thu hồi" mà anh thích (viên đỏ
// góc trên-phải của ô, hàm
// ZUSRewriteApplyBadge) xưa nay chỉ
// gắn cho tin MEDIA. Bản này mở đúng
// cơ chế huy hiệu sẵn có đó cho tin
// chữ, không sửa hàm huy hiệu, không
// sửa đường media: (1) thêm SỔ HUY
// HIỆU TIN CHỮ — bản song song của sổ
// media (tập riêng, file riêng
// RecalledTextIds.plist, nạp một lần
// bằng dispatch_once, khoá
// @synchronized trên chính tập, chỉ
// ghi đĩa khi có mã mới, không
// trần/khử — y hệt sổ media); nhánh
// tin chữ của cửa thu hồi ghi mã vào
// sổ này sau mỗi lần khôi phục thành
// công (cả tin đến lẫn tự thu hồi);
// (2) móc hiển thị tra thêm sổ này cho
// entity không-phải-media và gọi
// nguyên ZUSRewriteApplyBadge; gỡ huy
// hiệu khi ô tái dùng đã có móc
// prepareForReuse lo sẵn. Cửa thu hồi
// chỉ có entity, không có tay nắm
// item/cell (đường media cũng vậy —
// gắn ngay chỉ có ở móc provider vốn
// nhận item), nên huy hiệu do lượt
// hiển thị gắn; khôi phục có set
// needUpdateSize nên ô hiển thị lại
// ngay. (3) BONG BÓNG SẠCH: chữ ghi
// vào entity nay là NGUYÊN nội dung
// gốc, bỏ thẻ chữ nối đuôi — bong
// bóng chỉ còn nội dung, dấu thu hồi
// là viên đỏ. Mọi bước khôi phục còn
// lại giữ nguyên từng dòng (thứ tự
// nguồn, kho nội dung gốc, xoá cache
// mention/RTF, kỷ luật ghi-có-điều-
// kiện 1.4.35 — nay so chữ hiện tại
// với nguyên văn sạch). Mọi thứ khác
// giữ nguyên bộ code 1.4.53.
// 1.4.53 — TỰ THU HỒI TIN CHỮ CŨNG GIỮ
// BONG BÓNG (anh duyệt 2026-12-06 22:15
// — ngoại lệ duy nhất chạm lớp viết-lại,
// đúng một nhánh của nó; mọi thứ khác
// giữ nguyên bộ code hoàn chỉnh của
// 1.4.52: đếm ngược, logic 45 cửa, kho
// thu hồi + cất sớm tin đi, toàn bộ làm
// mờ danh sách, pháp chứng 1.4.51):
// chẩn đoán từ code ở vòng 1.4.52 — cửa
// UndoChatProcessor.updateUndoMessage-
// Content: của lớp viết-lại cố ý CHO
// QUA tin tự thu hồi ngay đầu hàm
// ZUSRewriteUpdateUndo (ZUSRewriteOwn-
// Recall đúng thì gọi gốc và trả về,
// trước mọi logic khôi phục), nên tin
// mình tự thu hồi chỉ còn thẻ mà mất
// nội dung (log ZUS11: cửa chạy lúc
// 21:22:15 và 21:23:27, cờ tự thu hồi=1,
// media=0). Bản này sửa đúng nhánh đó:
// tự thu hồi MEDIA vẫn cho qua như cũ;
// tự thu hồi TIN CHỮ thì không gọi gốc
// ở nhánh nữa mà chảy tiếp xuống luồng
// khôi phục chung — cùng thứ tự nguồn
// nội dung gốc (originTextRecallMsg →
// kho riêng ZUS.rewrite.original của
// lớp viết-lại → chữ hiện tại của
// entity, lúc ở cửa vẫn là nguyên văn),
// cùng thẻ "\n[Tin nhắn đã bị thu hồi]",
// cùng nuốt lệnh thu hồi. Dự phòng an
// toàn có sẵn trong luồng chung: không
// bóc được nội dung gốc nào thì gọi gốc
// để Zalo xử lý như cũ — không bao giờ
// ghi bong bóng rỗng hay chỉ-có-thẻ.
// Khôi phục thành công cho tin tự thu
// hồi ghi dòng riêng "đã giữ bong bóng
// tin TỰ thu hồi". Chuỗi nay khép kín
// cả hai phía: gửi → cất sớm (1.4.52)
// → thu hồi → bong bóng ở nguyên + thẻ
// đỏ. Mọi thứ khác giữ nguyên 1.4.52.
// 1.4.52 — KHO THU HỒI CẤT CẢ TIN ĐI
// (anh duyệt 2026-12-06 21:58; giữ nguyên
// bộ code hoàn chỉnh của 1.4.51 — đếm
// ngược, logic 45 cửa, đồng bộ luồng kho
// 1.4.47, toàn bộ làm mờ danh sách, lớp
// viết-lại kèm thẻ "[Tin nhắn đã bị thu
// hồi]" và móc UndoChatProcessor của nó,
// pháp chứng 1.4.51 — không đổi một dòng
// ngoài hai bucket của bản này): chẩn
// đoán từ code + log ZUS11 — khâu cất kho
// chỉ có một điểm gọi ở thời điểm thu
// hồi/nạp lại (ZUSNoteBlocked, nhóm 4,
// *TableItem) và không hề có điều kiện
// người gửi; tin mình vừa gửi rồi thu
// hồi ngay trong cùng phiên mở đoạn chat
// không qua điểm gọi đó khi nội dung còn
// nguyên, tới lúc cửa parser chạy thì
// nội dung trên item đã bị cửa entity
// thay trước nên cất trích rỗng. Bản này
// thêm đúng một đường cất SỚM: móc riêng
// trên cửa hiển thị ô chat (kiểm chữ ký
// "@B", gọi gốc trước) — tin chữ vừa hiện
// lên (kể cả tin mình vừa gửi) được cất
// ngay qua đúng ZUSVaultCaptureImpl:
// cùng chuỗi trích mã, cùng kho, cùng
// hàng đợi nối tiếp, cùng trần và khử
// trùng; cất mới ghi dòng riêng "đã cất
// 1 tin đi". Media không nằm trong vòng
// này. Mọi thứ khác giữ nguyên 1.4.51.
// 1.4.51 — TẮT GHI CHÚ THU HỒI + PHÁP
// CHỨNG TÍN HIỆU THU HỒI THẬT + SĂN KHUNG
// BONG BÓNG (anh duyệt 2026-12-06 20:09;
// làm mờ danh sách giữ nguyên đúng bộ
// code, chặn thu hồi giữ nguyên, logic
// 45 cửa chặn không đổi một dòng): log
// máy thật 1.4.50 chốt tín hiệu đánh dấu
// của ghi chú là SAI — cửa
// updateUndoWithParser: chạy qua mọi tin
// mỗi lần nạp đoạn chat (124 lần chặn
// trong một phiên, 8 dấu dồn trong 1
// giây lúc mở chat) nên tin thường cũng
// bị đánh dấu, và ghi chú neo ở dải trên
// của ô nên lệch vị trí. Bản này: (a)
// tắt hẳn khâu đánh dấu + ghi chú (gỡ
// lời gọi trong ZUSNoteBlocked — hàm
// trở về nguyên dạng 1.4.49 — không lắp
// móc ghi chú, lần chạy đầu xoá sạch
// tập bền "recalledKept", helper của
// 1.4.50 gỡ bỏ); (b) pháp chứng CHỈ GHI
// LOG: dấu vân tay trạng thái (item +
// parser) ở 40 lần chặn thu hồi đầu mỗi
// phiên và rà soát một lần các cửa ứng
// viên recall/undo/revoke trên các lớp
// dữ liệu chat đã biết — để tìm tín
// hiệu phân biệt thu hồi thật; (c) săn
// khung bong bóng: dump cây con của 3
// ô chat đầu mỗi phiên qua móc hiển thị
// ô (kiểm chữ ký, thân chỉ ghi log) để
// vòng sau neo ghi chú đúng bong bóng.
// 1.4.50 — CHỐNG THU HỒI: GHI CHÚ NGHIÊNG
// "Tin nhắn đã bị thu hồi" TRÊN BONG BÓNG
// ĐÃ GIỮ + SỬA TRỄ NHỊP PHỤC VỤ MENU (anh
// chốt 2026-12-06 19:43–19:46: phương án
// "chặn + giữ nguyên + gắn ghi chú" thay
// cho chế tin giả đẩy lại; làm mờ danh
// sách của 1.4.49, sửa văng kho 1.4.47,
// gửi đếm ngược 1.4.43 và bản sửa chữ của
// Anonymous giữ nguyên từng dòng; logic
// 45 cửa chặn — các quyết định chặn —
// không đổi một dòng, bản này chỉ THÊM
// một lời gọi đánh dấu tại điểm chặn thu
// hồi): (a) mỗi lần cửa thu hồi bị chặn
// trên một *TableItem, ngoài khâu cất kho
// sẵn có, mã tin (bóc bằng đúng chuỗi
// trích của khâu cất kho) được ghi vào
// tập bền "recalledKept" trong kho prefs
// chung — tối đa 500 mã gần nhất, FIFO,
// mọi ghi/đọc qua hàng đợi nối tiếp của
// kho; móc hiển thị ô chat
// ALChatTableItemCell.displayTalkTableItem:
// shouldRetryDownload: (kiểm chữ ký "@B"
// trước khi gắn) gọi gốc nguyên vẹn rồi
// gắn nhãn nghiêng xám "Tin nhắn đã bị
// thu hồi" (tag 0x5A554250, neo dải trên
// contentView của ô — mã hiện có không có
// tay nắm view bong bóng) cho ô có mã đã
// đánh dấu, và gỡ nhãn sót khi ô tái dùng
// cho tin chưa đánh dấu; dấu không tự xoá
// ở bản này. (b) Sửa trễ nhịp phục vụ
// menu: bỏ hai nhịp cố định +0.35/+0.9
// giây (log 1.4.49: nhịp đầu chạy khi cửa
// sổ menu chưa dựng nên dòng chỉ đáp ở
// nhịp sau) — nay khâu canh thăm 0.1 giây
// tối đa 1.5 giây gắn dòng NGAY khi cửa
// sổ menu + hộp popup vừa hiện; hết 1.5
// giây mà cửa sổ không hiện thì chạy một
// lần phục vụ tầng 2 đúng khuôn cũ; dòng
// log phục vụ ghi kèm độ trễ "(sau x
// giây)". Đồng hồ canh tự gỡ 0.25 giây
// và mọi cơ chế phục vụ/gỡ giữ nguyên.
//
// 1.4.49 — GẮN DÒNG LÀM MỜ VÀO POPUP MẶC
// ĐỊNH CỦA ZALO + NÚT NỔI DỰ PHÒNG PHÍA
// TRÊN POPUP + ĐỒNG HỒ CANH VIẾT LẠI
// (anh duyệt bản chốt minh hoạ 2026-12-06
// 19:14; sửa văng kho thu hồi 1.4.47, chọn
// nhãn 1.4.47, mờ ảnh chụp + áp ăn liền
// 1.4.48, gửi đếm ngược 1.4.43 và bản sửa
// chữ của Anonymous giữ nguyên từng dòng;
// logic 45 cửa chặn không đổi một dòng):
// pháp chứng 1.4.48 đã tìm thấy menu thật
// — nó nằm ở cửa sổ RIÊNG
// _ZDSMenuContainerWindow (level 499),
// trong có _ZDSMenuContainerRootView →
// ZDSPopoverContainerView (240x306); các
// mục menu là nội dung SwiftUI bên trong
// ZDSMenuHostingView, KHÔNG tồn tại dạng
// view con nên không có hộp mục chung để
// chen vào — bản này gắn dòng của ZUS làm
// view con CUỐI của chính
// ZDSPopoverContainerView và NỚI chiều
// cao hộp thêm đúng chiều cao dòng (ghi
// lại chiều cao gốc + cờ đã nới để đồng
// hồ canh trả lại khi gỡ). (A) TẦNG 1 —
// ở hai nhịp phục vụ +0.35/+0.9 giây sau
// khi bắt ô: quét mọi cửa sổ của mọi
// scene tìm cửa sổ menu (tra lớp theo
// tên), tìm hộp popup trong đó, gắn dòng
// (tag 0x5A55424F, cao 44, cỡ chữ theo
// nhãn mẫu trong hộp nếu có — thường
// không có nên dùng hệ thống 15) với chữ
// theo trạng thái chỉ định hiện tại; ghi
// log khung popup trước/sau và hẹn kiểm
// lại sống còn ở +0.5 giây (dòng còn
// trong cây không, chiều cao nới còn giữ
// không — chỉ ghi log). Chạm dòng: ghi
// chỉ định theo đúng đường bảng (hàm
// dùng chung ZUSListWriteDesignation),
// áp lại ngay, đóng menu (bắn target của
// cử chỉ chạm trên
// _ZDSMenuContainerRootView — đọc bằng
// đường bóc targets sẵn có; hụt thì ẩn
// thẳng cửa sổ menu — kèm khâu đóng
// overlay sẵn có của 1.4.48 lên cửa sổ
// chính). (B) TẦNG 2 — cả hai nhịp đều
// hụt tầng 1 thì hiện NÚT NỔI sẵn có
// (thẻ kính mờ tối, tag 0x5A55424E) ở
// TRONG cửa sổ menu, phía TRÊN popup
// (y = đỉnh popup − 54, x/rộng theo
// popup, đưa lên trước nhất trong view
// gốc menu); cửa sổ menu cũng không có
// thì ngã về khuôn 1.4.48 trong cửa sổ
// chính (trên/dưới thẻ ảnh chụp dòng).
// Mỗi lượt ấn giữ chỉ MỘT trong hai tầng
// hiện; log ghi rõ tầng nào phục vụ. (C)
// ĐỒNG HỒ CANH VIẾT LẠI — bản 1.4.48 canh
// "ZDSOverlay còn trong cửa sổ chính"
// mà overlay đó thường trú nên số lần tự
// gỡ trên máy thật là 0, nút sống mãi
// sang cả màn chat. Nay nhịp canh 0.25
// giây canh CỬA SỔ MENU đã bắt (weak):
// cửa sổ mất/ẩn/alpha < 0.05 thì gỡ; kèm
// CHỐT CUỘN: độ lệch contentOffset.y của
// UICollectionView danh sách so với mốc
// lúc phục vụ > 2pt thì gỡ. Gỡ = bỏ dòng
// (trả chiều cao hộp nếu đã nới và hộp
// còn) + bỏ nút nổi + tắt đồng hồ, log
// ghi lý do. (D) PHÁP CHỨNG TỈA: bỏ dump
// +2.5 giây và bỏ dump cây CALayer của
// ZDSOverlay (chốt là đường chết: đúng 1
// layer); giữ dump mọi cửa sổ ở +1.5
// giây.
//
// 1.4.48 — NÚT NỔI LÀM MỜ THAY KHÂU CHÈN
// MENU + MỜ KIỂU ẢNH CHỤP + ÁP MỜ ĂN LIỀN
// (anh duyệt hướng nút nổi 2026-12-06
// 18:29; sửa văng kho thu hồi của 1.4.47,
// gửi đếm ngược đã chạy thật ở 1.4.43 và
// bản sửa chữ của Anonymous giữ nguyên
// từng dòng; logic 45 cửa chặn không đổi
// một dòng): (A) NÚT NỔI THAY KHÂU CHÈN —
// log 1.4.47 chốt: ZDSOverlay là view RỖNG
// (dump cây con = đúng 1 view), thẻ ảnh
// chụp dòng (UIImageView 366x72) là view
// con TRỰC TIẾP của cửa sổ đứng cạnh
// overlay, các mục menu thật không nằm
// trong cây view của cửa sổ chính ở mọi
// mốc đã dump — khâu chèn mục vào menu
// (1.4.46/1.4.47) là đường chết, xoá hẳn
// (hàm chèn + chấm điểm hộp chứa + các
// hàm phụ chỉ nó dùng). Thay vào đó, sau
// khi khâu bắt ô (giữ nguyên: leo từ view
// của cử chỉ ấn giữ lên ô, phân giải
// cachedItem → threadid) hẹn +0.35/+0.9
// giây: hiện NÚT NỔI ngay dưới thẻ ảnh
// chụp dòng — thẻ kính mờ tối bo tròn
// (tag 0x5A55424E, cao 44, rộng/x theo
// thẻ; thẻ gần đáy thì nút nhảy lên trên
// thẻ), chữ "Làm mờ tin nhắn này" / "Bỏ
// làm mờ tin nhắn này" theo trạng thái
// chỉ định hiện tại. Chạm nút: ghi chỉ
// định theo đúng đường bảng (bước ghi
// tách thành ZUSListWriteDesignation
// dùng chung với tay chạm cũ), áp lại
// ngay, đóng menu bằng khâu đóng sẵn có,
// gỡ nút. Đồng hồ canh 0.35 giây tự gỡ
// nút khi menu đóng hoặc có lượt ấn giữ
// mới (thế hệ ấn giữ tăng ở mỗi lần bắt
// ô). Nút chỉ hiện qua đúng đường bắt ô
// có threadid này. (B) MỜ KIỂU ẢNH CHỤP —
// anh chê dạng cũ "kỳ": miếng kính mờ
// cứng 296x20.7 dán trong nhãn, to hơn
// dòng chữ. Nay: chụp chính dòng chữ của
// nhãn xem trước thành ảnh (vẽ layer ở
// tỉ lệ màn hình), làm mờ gaussian ≈7
// qua CoreImage (tra lớp động vì
// Makefile không link CoreImage; kẹp mép
// CIAffineClamp; CIContext dùng chung),
// đặt ảnh trong UIImageView ngay trên
// nhãn đúng khung của nhãn và ẩn nhãn
// thật — nhìn như chính chữ bị mờ, mép
// mềm. Vẫn cùng tag 0x5A55424C nên khâu
// kiểm lại +0.5 giây và hai nhịp gia cố
// giữ nguyên (gia cố cho dạng ảnh: bám
// khung hiện tại của nhãn, chỉ chụp lại
// khi cỡ hoặc chữ của nhãn đổi — ô tái
// dùng tự chụp đúng chữ mới). Gỡ mờ qua
// một hàm gỡ chung: gỡ view mờ + trả
// nhãn về hiện. Chuỗi chụp/lọc hỏng ở
// mắt nào thì ngã về dạng kính cũ giữ
// nguyên làm dự phòng; dòng log PHỦ MỜ
// ghi kèm kiểu=ảnh mờ / kiểu=kính (dự
// phòng). Khâu chọn nhãn (1.4.47: vùng
// phụ đề trước, dự phòng hình học) không
// đổi. (C) ÁP MỜ ĂN LIỀN — bản cũ ghi chỉ
// định xong phải chờ ô xếp lại bố cục
// mới thấy mờ. Nay mọi điểm ghi chỉ định
// (tay chạm nút nổi + công tắc "Làm mờ
// đoạn này" trong bảng ZUS, gọi tại đúng
// điểm ghi của nhánh perbool) đều hẹn áp
// lại ở +0.05 giây lên mọi ô đang hiện
// của UICollectionView danh sách; kèm
// móc viewWillAppear của
// InboxViewController (kiểm mã hoá
// v20@0:8B16 trước khi gắn, gọi orig
// nguyên vẹn) — quay lại tab Tin nhắn là
// áp lại ngay, và chỉ áp khi ít nhất một
// kho chỉ định không rỗng. (D) PHÁP
// CHỨNG NỀN (chỉ ghi log): ở +1.5/+2.5
// giây sau mỗi lần bắt ô, dump MỌI cửa
// sổ của mọi scene (cây con sâu 6, tối
// đa 250 view/cửa sổ; cửa sổ không phải
// ZARootWindow đánh dấu ">>>") + cây
// CALayer của ZDSOverlay (sâu 6, tối đa
// 200 lớp) — tiếp tục săn menu thật của
// Zalo cho vòng sau nếu cần.
//
// 1.4.47 — SỬA VĂNG (ĐỒNG BỘ LUỒNG KHO THU
// HỒI) + NHẮM ĐÚNG NHÃN XEM TRƯỚC + BẮT Ô
// MENU QUA CỬ CHỈ ẤN GIỮ (anh duyệt gói gộp
// 2026-12-06 18:05; gửi đếm ngược đã chạy
// thật ở 1.4.43 và bản sửa chữ của
// Anonymous giữ nguyên từng dòng; logic 45
// cửa chặn không đổi một dòng): (0) SỬA
// VĂNG — file .ips Zalo-2026-12-06-175420
// (anh gửi 18:04): văng 17:54:18,
// EXC_BAD_ACCESS tại 0x78 trên luồng phụ
// xử lý loạt tin (dispatch_apply), ngăn
// xếp Zalo → ZUS.dylib →
// setObject:forKeyedSubscript: ×2; log
// cùng giây đó là cụm "kho thu hồi: đã
// cất 1 tin" dồn dập xen các dòng chặn
// thu hồi — các cửa thu hồi chạy SONG
// SONG trên nhiều luồng phụ mà kho không
// có khoá nào: từ điển parser đi cùng
// (gVaultParsers) bị ghi đồng thời, và
// vòng đọc–sửa–ghi kho trong prefs của
// hàm cất tin cũng đua nhau. Nay MỌI lần
// chạm vào kho (cất parser, lấy parser,
// cất tin — toàn thân hàm cất) chạy nối
// tiếp qua MỘT hàng đợi riêng của kho
// (dispatch_queue_create serial + khoá
// specific để lời gọi lồng nhau chạy
// thẳng, không kẹt); lần dùng kho đầu
// tiên ghi "kho thu hồi: đồng bộ luồng
// đã bật". Rà cùng họ trên đường xử lý
// tin: sổ mã media của lớp viết-lại nạp
// bằng dispatch_once (bản cũ tạo tập
// không khoá, hai luồng có thể khoá trên
// hai tập khác nhau), sổ mã đã xử lý của
// lớp viết-lại (gRewriteProcessedIds —
// tra/thêm không khoá) nay qua một khoá
// @synchronized riêng; các sổ đã có khoá
// sẵn (gJournal, gCalledOnce, gOrigs/
// gCats, file prefs) giữ nguyên; bản đồ
// tên kho (gVaultNameMap) chỉ được gọi
// từ màn hình kho trên luồng giao diện
// nên để nguyên. Hành vi cất giữ nguyên:
// cùng khoá, cùng nội dung, cùng giới
// hạn 200, cùng các dòng log — chỉ thêm
// tính nối tiếp. Đây cũng là nghi phạm
// chính của vụ "mới mở app có lúc sập"
// anh báo từ 2026-12-05 (mở app = Zalo
// đồng bộ loạt tin = đúng cửa sổ đua
// này). (1) NHẮM ĐÚNG NHÃN XEM TRƯỚC —
// log 1.4.46: dòng áp mờ ghi khung
// {{342, 21}, {32, 14}} — lớp mờ sống
// khoẻ nhưng đáp lên NHÃN GIỜ ở mép phải
// dòng, vì vòng chọn cũ lấy "nhãn còn
// lại có chữ dài nhất" mà nhãn xem trước
// thật không thắng nổi (chữ của nó có
// thể nằm ở attributedText). Nay chọn
// theo cấu trúc: TRƯỚC TIÊN tìm trong
// vùng phụ đề của InboxListItem (biến
// _subtitleView, hụt thì _middleBottom —
// đọc ivar phòng thủ, kiểm mã hoá) lấy
// nhãn rộng nhất trong vùng đó; DỰ
// PHÒNG hình học: nhãn rộng nhất có bề
// rộng >= 120 ở nửa dưới của ô, loại
// nhãn bắt đầu trong vùng đuôi (x >= bề
// ngang ô − 70 — chỗ nhãn giờ đứng).
// Dòng log PHỦ MỜ nay kèm 12 ký tự đầu +
// lớp của nhãn đích để đối chiếu. Cơ
// chế lớp mờ (tag 0x5A55424C trong nhãn,
// khung nới, hai nhịp gia cố, quyết
// định) giữ nguyên. (2) BẮT Ô MENU QUA
// CỬ CHỈ ẤN GIỮ — log 1.4.46: móc
// _handleMenuGesture: gắn đủ cả ba lớp
// ô (mã hoá v24@0:8@16) mà KHÔNG nổ lần
// nào; đường quan sát viên thì nổ thật
// nhưng không mang theo ngữ cảnh ô. Nay
// tại điểm nổ của quan sát viên: leo từ
// view của chính cử chỉ lên ô chứa nó
// (một trong ba lớp ô), phân giải
// cachedItem → threadid/uid/nhóm, điền
// ĐÚNG các biến ngữ cảnh hàm chèn đọc,
// rồi hẹn chèn +0.35/+0.9 giây như cũ —
// và khâu bắt chạy ở MỌI lần ấn giữ
// (bản cũ bị cổng "dump một lần/phiên"
// chặn từ lần ấn thứ hai). Ba thân móc
// _handleMenuGesture: bỏ khâu bắt ô,
// chỉ còn ghi log (giữ giá trị điều tra
// mã hoá). Đường phân giải theo vị trí
// thẻ ảnh giữ làm dự phòng cuối, nhưng
// các dòng log chèn nay ghi đủ số trung
// gian: khung thẻ, phần giao tốt nhất
// (%), threadid đã bắt.
//
// 1.4.46 — CHÈN MỤC "LÀM MỜ TIN NHẮN NÀY"
// VÀO MENU ẤN GIỮ + GIA CỐ KHÂU VẼ (anh
// dặn 2026-12-06 "làm luôn đi để a test 1
// lần" — làm THẬT tính năng để anh test
// một lần thay vì cài bản pháp chứng
// 1.4.45 trước; thiết kế chốt 2026-12-04,
// anh nhắc lại nguyên văn 16:59: ở bảng
// tin bên ngoài, ấn giữ một người/group
// -> bảng như bình thường thêm một dòng
// "Làm mờ tin nhắn này", chọn là áp dụng
// liền; muốn mở thì ấn giữ lại, dòng đó
// hiện "Bỏ làm mờ tin nhắn này", chọn là
// hết mờ liền; chỉ dòng chữ xem trước
// mờ, tên/ảnh/giờ giữ nguyên, chạm vào
// dòng vẫn mở đoạn chat như thường. Gửi
// đếm ngược đã chạy thật ở 1.4.43 và bản
// sửa chữ của Anonymous giữ nguyên từng
// dòng): (A) CHÈN MỤC MENU — thân móc
// _handleMenuGesture: của 1.4.45 (giữ
// nguyên: kiểm khuôn v@:@, gọi orig, ghi
// log) gọi thêm khâu bắt ô: giữ ô (weak)
// + threadid/uid/nhóm qua đường
// cachedItem, hẹn chèn ở +0.35 và +0.9
// giây; đường quan sát viên ấn giữ
// 1.4.44 cũng hẹn chèn cùng hàm làm dự
// phòng — đường đó không bắt được ô thì
// hàm chèn tự phân giải đoạn theo VỊ
// TRÍ (ô danh sách nào trong cửa sổ
// giao nhiều nhất với thẻ ảnh chụp dòng
// trong ZDSOverlay). Hàm chèn: tìm
// ZDSOverlay (bản thêm sau cùng ở tầng 1
// của cửa sổ), thu trọn cây con, xác
// định thẻ ảnh chụp dòng (UIImageView
// rộng >= 300, cao 40..130) để loại cây
// con của nó, rồi CHẤM ĐIỂM hộp chứa:
// view có >= 2 view con "giống mục"
// (UIControl / có cử chỉ chạm / chứa
// UILabel chữ ngắn 1..40 ký tự), cộng
// điểm khi các mục con xếp cột đều nhau;
// thắng = điểm cao nhất (sâu hơn thắng
// khi bằng điểm, nhỏ hơn thắng tiếp).
// Gắn dòng của ZUS (UIView, tag
// 0x5A55424D) xuống cuối hộp chứa: khung
// theo mục mẫu (x/rộng/cao của mục con
// đầu tiên cao >= 30, hụt thì cao 44),
// nhãn theo cỡ chữ + màu chữ + lề trái
// của nhãn mẫu (hụt thì 16/16), chữ theo
// trạng thái chỉ định hiện tại của đoạn
// ("Bỏ làm mờ tin nhắn này" / "Làm mờ
// tin nhắn này" — đọc bằng đúng các đầu
// vào khâu áp mờ tra); nới chiều cao
// hộp chứa khi dòng vượt đáy hộp, và
// nới thêm thẻ nền khi xác định được
// ĐÚNG MỘT thẻ tổ tiên có màu nền ôm
// hộp chứa (mơ hồ thì không nới thẻ —
// dòng chồng lên vẫn hơn vỡ bố cục).
// Tìm không ra hộp chứa thì ghi tóm tắt
// điểm các ứng viên và để nguyên menu
// gốc; bản dump ZDSOverlay +1.2 giây
// của 1.4.45 giữ nguyên làm bản đồ dự
// phòng. CHẠM dòng của ZUS: ghi chỉ
// định theo ĐÚNG đường bảng ZUS — cờ
// blurchat trong kho perChat theo
// threadid (bật ghi @YES, tắt xoá khoá;
// ghi kho + rung chuông Darwin + nạp
// lại cài đặt), đoạn 1-1 có uid thì
// gương thêm sổ uid bằng đúng nhánh 1-1
// của ZUSListMenuSetDesignated; rồi
// áp/gỡ mờ NGAY (leo từ ô đã bắt lên
// UICollectionView, chạy thân áp lên
// mọi ô đang hiện; hụt thì ngã về
// ZUSListMenuRefreshVisible); rồi đóng
// menu — ưu tiên bắn target/action của
// cử chỉ chạm gắn trên chính ZDSOverlay
// hoặc view con nền phủ >= 90% overlay
// (đọc bằng đường bóc targets của
// 1.4.44), không đọc được thì gỡ thẳng
// ZDSOverlay khỏi cửa sổ; cuối cùng dọn
// ngữ cảnh đã bắt. (B) GIA CỐ KHÂU VẼ —
// khâu áp và quyết định mờ GIỮ NGUYÊN;
// chỉ thêm hai nhịp gia cố ở +0.1 và
// +0.5 giây sau mỗi lần áp (đường áp
// THÊM lẫn đường áp GIỮ — điểm trả về
// sớm khi lớp mờ đã tồn tại nay hẹn gia
// cố trước khi trả về, quyết định không
// đổi): bám ô + nhãn đã bắt ở điểm áp
// (weak), đọc lại bounds HIỆN TẠI của
// nhãn, đặt lại khung lớp mờ =
// CGRectInset(bounds, -4, -2), đưa lớp
// mờ lên trước nhất trong các view con
// của nhãn; ghi log khung nhãn hiện tại
// + khung lớp mờ + giá trị clipsToBounds
// của nhãn (chỉ ghi, không đổi). Log
// khâu vẽ + kiểm lại +0.5 giây của
// 1.4.45 giữ nguyên. Toàn bộ pháp chứng
// 1.4.44 + 1.4.45 (tay cầm, dump cửa sổ,
// dump ZDSOverlay, quyết định từng ô,
// móc log _handleMenuGesture:) giữ
// nguyên làm bằng chứng dự phòng cho
// vòng này.
//
// 1.4.45 — PHÁP CHỨNG MỜ DANH SÁCH VÒNG 2:
// MÓC LOG _handleMenuGesture: + DUMP TRỌN
// CÂY ZDSOverlay + LOG KHÂU VẼ (anh chốt
// gói 2026-12-06; vòng này vẫn CHỈ ghi
// log + quan sát — không đổi hành vi của
// bất kỳ tính năng nào; gửi đếm ngược đã
// chạy thật ở 1.4.43 và bản sửa chữ của
// Anonymous giữ nguyên từng dòng): log
// 1.4.44 (phiên 16:36) trả về đủ ba đáp
// án: (A) tay cầm mở menu chính là
// method _handleMenuGesture: của CHÍNH
// lớp ô (cử chỉ _menuGesture của cả ba
// lớp ô đều trỏ về chính ô ->
// _handleMenuGesture:; hai cử chỉ của
// InboxListItem chỉ là máy vuốt); (B)
// menu tuỳ biến là ZDSOverlay — lớp
// phủ toàn màn hình mọc ở tầng trên
// cùng của ZARootWindow sau ấn giữ,
// bên trong có thẻ ảnh chụp dòng vừa
// ấn (366×72 ở y≈553) — nhưng các MỤC
// menu thật chưa chụp được (dump cửa
// sổ vòng trước chỉ sâu 4 tầng và
// chụp ở +0.8 giây); (C) quyết định mờ
// của đoạn 213497080 đọc "sẽ phủ mờ"
// (chỉ định có trong kho blurchat,
// công tắc tổng bật) — logic đúng tới
// quyết định, điểm chết nằm TRONG
// khâu vẽ. Bản này gắn ba máy ghi
// vòng 2: (A) MÓC LOG-ONLY
// _handleMenuGesture: — tại điểm lắp
// móc layout của danh sách: đọc mã
// hoá của method ở cả ba lớp ô và ghi
// log; CHỈ gắn móc khi mã hoá đúng
// khuôn một tham số object (trả void,
// đúng 1 tham số thật là object — họ
// v@:@; khác khuôn thì chỉ ghi log,
// không móc lớp đó — bài học #54);
// thân móc gọi orig nguyên vẹn rồi
// mới ghi (tối đa 4 dòng/phiên): lớp
// ô, trạng thái cử chỉ (đọc qua tham
// số sau khi kiểm isKindOfClass
// UIGestureRecognizer) và threadid
// của ô qua đường cachedItem. (B)
// DUMP TRỌN CÂY ZDSOverlay — cùng
// điểm nổ của quan sát viên ấn giữ
// 1.4.44, hẹn thêm một bản dump ở
// +1.2 giây (bản dump cửa sổ nông ở
// +0.8 giây giữ nguyên): tìm
// ZDSOverlay trong các view tầng 1
// của cửa sổ chứa danh sách (lớp tra
// một lần bằng NSClassFromString,
// lấy bản thêm SAU CÙNG; không thấy
// thì ghi rõ), dump TOÀN BỘ cây con
// của nó — không giới hạn độ sâu,
// tối đa 300 view, ngăn xếp tường
// minh, thu vào mảng giữ tham chiếu
// trước rồi mới ghi, cùng khuôn dump
// thanh nhập (thụt lề theo độ sâu,
// khung quy về cửa sổ, ẩn, alpha, hậu
// tố cử chỉ, targets/actions hỏi
// riêng từng sự kiện); riêng lá
// UILabel/UIButtonLabel thì kèm chữ
// đang hiện (khi ngắn) để đọc được
// tên các mục menu. (C) LOG KHÂU VẼ —
// ngay tại điểm áp mờ thật (sau khi
// lớp mờ được gắn vào nhãn xem
// trước): mỗi threadid một lần, tối
// đa 6 dòng/phiên: view đích (lớp,
// khung trong ô, khung trong cửa sổ)
// và lớp mờ thật (superview, khung,
// hiệu ứng); kèm một lần kiểm lại ở
// +0.5 giây trên hàng chờ chính: lớp
// mờ còn nằm trong cây của ô không
// (tra bằng đúng tag 0x5A55424C mà
// khâu áp dùng), khung và superview
// lúc đó — chốt lớp mờ chết ở đâu:
// không được gắn, gắn sai khung, hay
// bị gỡ sau khi gắn. Có ba máy ghi
// này, bản sau mới chèn mục "Làm mờ
// dòng này" vào đúng cấu trúc menu
// ZDS và sửa đúng điểm chết của khâu
// vẽ.
//
// 1.4.44 — PHÁP CHỨNG MỜ DANH SÁCH: SĂN
// TAY CẦM MENU ẤN GIỮ + LOG QUYẾT ĐỊNH
// TỪNG Ô (anh chốt gói 2026-12-06; vòng
// này CHỈ ghi log + quan sát — không đổi
// hành vi của bất kỳ tính năng nào; gửi
// đếm ngược đã chạy thật ở 1.4.43 và bản
// sửa chữ của Anonymous giữ nguyên từng
// dòng): log 1.4.43 (phiên 15:55) cho
// thấy phía danh sách đã đủ hết mà vẫn
// 0 lớp mờ — mô hình lấy được qua
// cachedItem (threadid + uid), móc
// layoutSubviews đã gắn lên cả ba lớp
// ô, đoạn 213497080 đã chỉ định mờ qua
// bảng — nhưng chưa một lớp mờ nào
// được vẽ; và menu ấn giữ dòng không
// đi qua hai cửa đã dò
// (presentViewController +
// showChatLabelSettingActionSheetWithLog:
// gắn đủ mà 0 lần nổ qua mọi phiên), VC
// danh sách cũng không khai menu ngữ
// cảnh UIKit. Ấn giữ dòng chạy qua cử
// chỉ + block riêng của chính
// InboxListItem (_zdsLongPressedGesture
// → _onLongPressedActionHandler) và
// menu là view tuỳ biến. Bản này gắn ba
// máy ghi: (A) TAY CẦM — ngay trong
// luồng xếp bố cục của ô, mỗi lớp ô
// một lần mỗi phiên: đọc _menuGesture
// của ô và _zdsLongPressedGesture +
// _zdsPressedGesture của InboxListItem,
// ghi từng cặp target/action của chúng
// (đọc mảng targets trong @try, bóc
// target/action khỏi đối tượng bọc một
// cách phòng thủ) — chỉ mặt đối tượng +
// selector mở menu; đọc không được
// cũng ghi rõ thay vì im lặng. (B) DUMP
// CỬA SỔ SAU ẤN GIỮ — gắn handler dùng
// chung của ZUS làm target QUAN SÁT
// THUẦN vào chính _zdsLongPressedGesture
// của item (khử trùng hai lớp: soi
// targets sẵn có của cử chỉ + sổ các cử
// chỉ đã gắn; quan sát viên không bao
// giờ huỷ, chặn hay sửa cử chỉ gốc);
// khi một lần ấn giữ dòng bắt đầu
// (trạng thái Began), hẹn đúng MỘT bản
// dump cửa sổ sau 0.8 giây trên hàng
// chờ chính: cây con của cửa sổ chứa
// danh sách, sâu tối đa 4 tầng, tối đa
// 200 view, thu vào mảng giữ tham
// chiếu trước rồi mới ghi, cùng khuôn
// dump của đếm ngược; nền chụp ở lần
// xếp bố cục đầu phiên (lớp các view
// tầng 1 của cửa sổ) — nhánh tầng 1
// nào có lớp KHÔNG nằm trong nền thì
// mọi dòng của nhánh mang tiền tố
// ">>>" (menu tuỳ biến sẽ tự sáng
// lên). (C) QUYẾT ĐỊNH TỪNG Ô — ngay
// tại điểm quyết định mờ trong móc
// layout: mỗi threadid một lần, tối
// đa 12 dòng/phiên, ghi ĐÚNG các đầu
// vào quyết định thật sự tra (threadid
// có trong kho blurchat theo đoạn
// không, uid có trong sổ uid không,
// công tắc mờ tổng) kèm kết luận ("sẽ
// phủ mờ" / "không chỉ định" / "thiếu
// uid lẫn threadid") — chốt điểm gãy
// giữa chỉ định và khâu vẽ. Có ba máy
// ghi này, bản sau mới chèn mục menu
// + sửa khâu vẽ một lần cho trúng.
//
// 1.4.43 — NỐI BỘ TÌM VÀO NÚT GỬI THẬT +
// CHỐT CHẶN TRƯỚC KHI BẤM HẾT GIỜ (anh
// chốt gói 2026-12-06 sau khi duyệt mẫu vị
// trí nút; điều kiện giữ nguyên bản sửa
// chữ của Anonymous vẫn giữ — vòng này chỉ
// đụng tính năng gửi đếm ngược): dump
// riêng thanh nhập của 1.4.42 (phiên
// 14:58) chốt dứt điểm nút gửi thật của
// Zalo 26.x: thanh KBToolbarView KHÔNG có
// nút gửi riêng — mọi nút dùng chung lớp
// PromoteButton và chung action
// KBToolbarView -> toolbarDidPress: (phân
// biệt bằng chính nút được bấm); lúc có
// chữ, nút PromoteButton HIỆN HÌNH ở rìa
// PHẢI nhất ({{336,431},{48,48}}, alpha
// 1.00, icon 28x26) chính là nút mà icon
// của nó biến thành mũi tên gửi. Đếm
// TypoButton toàn cửa sổ: ĐÚNG MỘT bản,
// nằm mép trái {{0,431},{48,48}}, alpha
// 0.00 vĩnh viễn — thành viên tàng hình,
// không bao giờ là nút gửi; bộ tìm cũ
// loại PromoteButton nên lúc có chữ
// không còn ứng viên đặt được nào, ngã
// về TypoButton tàng hình rồi bị cổng
// chặn — nút phủ không bao giờ đặt được
// ở đoạn chat chính. Bản này: (A) NÚT
// GỬI LÚC CÓ CHỮ = PHẢI NHẤT HIỆN HÌNH —
// lõi đặt phủ hỏi trước hàm mới
// ZUSFindSendButtonRightmostPlaceableIn:
// chỉ loại PickerQualityButton,
// PromoteButton ĐƯỢC dự tuyển; thắng là
// ứng viên ĐẶT ĐƯỢC (không ẩn + alpha
// >= 0.05 + đã vào cửa sổ) có tâm-x
// trong cửa sổ lớn nhất; không có thì
// ngã về bộ tìm cũ nguyên vẹn; đường mở
// đoạn (ô trống) giữ đúng hành vi cũ.
// Dòng "nút gửi được chọn" của đường này
// ghi hậu tố "(nút hiện hình phải nhất
// lúc có chữ)" kèm khung trong cửa sổ
// của nút thắng. (B) CHỐT CHẶN TRƯỚC
// KHI BẤM HẾT GIỜ — trong
// ZUSCountdownExpire, ngay sau khi trả
// chữ về ô và TRƯỚC nhịp bấm: kiểm lại
// nút gửi thật còn đặt được (không ẩn,
// alpha >= 0.05, còn trong cửa sổ) và ô
// nhập hiện còn chữ; trượt một trong
// hai thì KHÔNG bấm — chữ để nguyên
// trong ô cho anh tự xử lý, phần dọn
// dẹp kết thúc như một lần huỷ (kho giữ
// đã xoá, số trên nút phủ đã dọn) và
// ghi log rõ lý do. Luật nhận (phải qua
// KBChatInputComponentView), cổng chặn
// của khâu đặt phủ, máy đếm/giữ/huỷ và
// bản sửa chữ của Anonymous giữ nguyên
// từng dòng.
//
// 1.4.42 — LỌC HIỆN HÌNH CHO BỘ TÌM NÚT
// GỬI + DUMP RIÊNG THANH NHẬP (anh chốt gói
// 2026-12-06; điều kiện kèm theo của anh:
// bản sửa chữ của Anonymous giữ NGUYÊN —
// vòng này chỉ đụng bộ tìm nút gửi + chẩn
// đoán đếm ngược, luật nhận vẫn loại ô sửa
// Anonymous đúng như 1.4.40/1.4.41): pháp
// chứng 1.4.41 (phiên 14:37) chốt term chặn
// khâu đặt phủ — nút TypoButton được chọn
// có alpha=0.00, CHƯA VÀO CỬA SỔ NÀO, khung
// nằm ở gốc toạ độ {{0,0},{48,48}}: nó là
// BẢN MA (bản mẫu/rời), cổng chặn nó là
// đúng, lỗi nằm ở khâu CHỌN vớ phải bản ma
// trong khi thanh lúc trống chỉ có đúng
// HPGrowingTextView + TypoButton +
// PromoteButton ×4, không nút gửi riêng; và
// dump toàn cụm lúc có chữ KHÔNG chạm được
// KBToolbarView (giới hạn 220 view bị
// KBContentView + ô chọn ảnh ăn hết), tên
// action trong dump in trống vì hỏi gộp
// UIControlEventAllEvents. Bản này: (A) BỘ
// TÌM NÚT GỬI CÓ CHUẨN ĐẶT ĐƯỢC — ứng viên
// chỉ tính khi không ẩn + alpha >= 0.05 +
// đã vào cửa sổ (đúng ba term cổng chặn vẫn
// đòi); ưu tiên ứng viên đặt được phải
// nhất, không có thì ngã về đúng lựa chọn
// cũ; dòng dò in cả alpha/có cửa sổ của
// từng ứng viên, dòng "nút gửi được chọn"
// ghi rõ đường thắng ("chọn theo lọc hiện
// hình" / "chọn dự phòng (không ứng viên
// hiện hình)"). Tập lớp ứng viên, hai lớp
// bị loại và cổng chặn của khâu đặt phủ giữ
// nguyên. (B) DUMP RIÊNG THANH NHẬP: mỗi
// phiên một lần ở lần có chữ đầu tiên, ngay
// trước khi đặt phủ — chỉ dump cây của
// KBToolbarView (tối đa 150 view), in
// targets/actions hỏi RIÊNG từng sự kiện
// (chạm nhả / chạm xuống / đổi trị) nên tên
// selector hiện đúng; kèm ĐẾM mọi
// TypoButton trong cửa sổ của ô nhập (tổng
// số + khung/ẩn/alpha từng bản, tối đa 6)
// để chốt có TypoButton THẬT nào đang sống
// hay không. Hai bản dump toàn cụm của
// 1.4.41 giữ nguyên.
//
// 1.4.41 — BẢN PHÁP CHỨNG ĐẾM NGƯỢC (chỉ
// thêm ghi log, KHÔNG đổi hành vi nào; anh
// chốt gói 2026-12-06): log test 1.4.40
// (phiên duy nhất 14:12) cho thấy luật nhận
// mới chạy đúng — ô nhập chính được nhận
// (chuỗi tổ tiên qua KBChatInputComponentView
// như kỳ vọng), ô sửa Anonymous bị loại đúng
// lý do — nhưng MỌI lần đặt phủ ở đoạn chat
// chính vẫn chết ở cổng kiểm tra hiện của
// nút được chọn (TypoButton): dòng log cũ
// chỉ nói "chưa hiện" mà không nói term nào
// chặn (ẩn / alpha dưới 0.05 / chưa vào cửa
// sổ). Và một nghi vấn lớn hơn vẫn treo: qua
// mọi vòng dò, kho nút UIButton trong thanh
// chỉ có PromoteButton ×4, TypoButton và
// PickerQualityButton thoáng qua — không
// nút nào đổi hiện/ẩn theo việc ô có chữ,
// trong khi nút gửi thật của Zalo phải hiện
// khi có chữ; nút gửi thật có thể là một
// UIControl khác hoặc một view bắt cử chỉ
// nằm ở chỗ khác trong cụm nhập. Bản này
// soi cả hai: (A) dòng log ở cổng chặn của
// khâu đặt phủ ghi rõ term nào trượt kèm
// trị số ẩn/alpha/có cửa sổ/khung trong cửa
// sổ của nút bị chọn; (B) DUMP TOÀN CÂY của
// cụm KBChatInputComponentView, mỗi phiên
// hai lần — một lần lúc mở đoạn, một lần
// lúc ô có chữ ngay trước khi đặt phủ —
// mỗi view một dòng: lớp, khung quy về cửa
// sổ, ẩn, alpha; UIControl kèm
// targets/actions của mọi sự kiện, view có
// bộ nhận diện cử chỉ kèm lớp của chúng;
// dòng nào có lớp hoặc action chứa "send"
// thì đánh dấu ">>>". Bản sau mới chốt nút
// gửi thật theo bằng chứng dump này.
//
// 1.4.40 — HAI SỬA TỪ LOG TEST 1.4.39 (2 phiên
// 13:23 + 13:24; anh chốt gói 2026-12-06):
// (1) ĐẾM NGƯỢC — CHỈ NHẬN Ô QUA CỤM NHẬP
// CHAT THẬT: luật không neo của 1.4.39 nhận
// đúng ô nhập chính (chuỗi tổ tiên qua
// KBChatInputComponentView > KBToolbarView >
// HPGrowingTextView > MyTextView >
// HPTextViewInternal) nhưng NHẬN NHẦM cả ô
// soạn của màn sửa Anonymous — ô UITextView
// thường, chuỗi tổ tiên qua
// UINavigationTransitionView / UIStackView,
// leo lên gặp khung chứa nút điều hướng
// _UIModernBarButton thế là lọt lưới: nút
// phủ bị đặt lên nút của màn sửa và đếm
// ngược chạy ngay tại đó (giữ tin, hết giờ
// bấm "gửi" vào nút điều hướng). Nay vòng
// leo tổ tiên của luật nhận phải chứa một
// view thuộc lớp KBChatInputComponentView
// (phân giải một lần bằng NSClassFromString,
// cache vào biến tĩnh; thiếu lớp thì coi
// như không khớp); ô bị loại vì thiếu cụm
// này ghi log tối đa 3 lần/phiên. (2) BỘ
// TÌM NÚT GỬI — LOẠI PickerQualityButton:
// log 1.4.39 phiên 13:23 cho thấy lúc ô có
// chữ bộ tìm chọn PickerQualityButton (nút
// chọn chất lượng ảnh, targets KBToolbarView
// -> toolbarDidPress:) làm "nút gửi" rồi
// khâu đặt phủ kết luận nó chưa hiện → nút
// phủ không bao giờ đặt được ở đoạn chat
// chính. Nay loại lớp này khỏi vòng chọn
// bằng đúng cơ chế đã loại PromoteButton;
// ứng viên thắng mới (kỳ vọng TypoButton) sẽ
// được dòng log "nút gửi được chọn" ghi
// danh ở lần test tới.
//
// 1.4.39 — HAI VIỆC TỪ LOG TEST 1.4.38 (phiên
// duy nhất 12:46, 1.201 dòng; anh chốt gói
// 2026-12-06): (1) ĐẾM NGƯỢC — BỎ NEO HẲN:
// cả hai neo của 1.4.38 đều trượt trên máy —
// lúc gõ bàn phím đang dựng, thanh nhập bị
// nhấc lên theo bàn phím nên bộ tìm thanh từ
// vc.view (kiểm tra hình học sát đáy) trả
// nil, ô phân giải ra trống; và cụm nhập
// KBChatInputComponentView / KBToolbarView
// là cụm BÁM THEO BÀN PHÍM, chuỗi superview
// của ô nhập không đi qua vc.view nên phép
// "nằm trong đoạn đang mở" cũng hụt → 0 lần
// nhận, 0 lần đặt phủ. Nay nhận ô khi cổng
// mở + đang có đoạn chat mở + đối tượng là
// UITextView + leo tổ tiên của CHÍNH ô đó
// gặp khung mà cây con cho ra nút gửi —
// khung đó là thanh của ô; đặt phủ theo cặp
// (thanh, ô) qua một lõi chung, gốc đặt là
// superview của thanh và được ghi vào
// gCDRootView, mọi tra/dọn nút phủ đi qua
// một hàm tìm chung (vc.view + gCDRootView).
// Kèm log chuỗi tổ tiên của ô nhập (1
// lần/phiên) và cột "nhận ô này" thay cột
// "khớp" trong nhật ký 6 lần bắn đầu. (2)
// MỜ DANH SÁCH — ĐỌC THẲNG threadid TỪ MÔ
// HÌNH: 1.4.38 đã lấy được mô hình qua
// cachedItem (lớp UXInboxMessageCellItem)
// nhưng trích mã vẫn trượt vì property
// thật tên 'threadid' (thường) trong khi
// lưới khoá hỏi 'threadId' (hoa I). Nay
// đọc 'threadid' bằng msgSend có kiểm tra
// mã hoá (nhận NSString lẫn NSNumber);
// mô hình có 'entity' thì chạy bộ trích
// mã entity sẵn có (ZUSVaultEntityID) lấy
// uid đoạn 1-1. Đối chỉ định theo hai
// khoá riêng: threadid ↔ cờ blurchat theo
// đoạn, uid ↔ sổ uid; dòng log mỗi ô in
// cả threadid lẫn uid.
//
// 1.4.38 — BA VIỆC TỪ LOG TEST 1.4.37 (418.354
// dòng, ~34 phiên; anh chốt gói 2026-12-06):
// (1) ĐẾM NGƯỢC — ĐỔI LUẬT CHẤP NHẬN Ô NHẬP:
// log 1.4.37 kết án dứt điểm: thông báo đổi chữ
// bắn đều, đối tượng là HPTextViewInternal (lớp
// con của UITextView — ô nhập của Zalo LÀ
// UITextView), cổng đều mở, nhưng đối chiếu
// danh tính "khớp ô nhập đoạn đang mở" = 0 Ở
// MỌI LẦN BẮN → 0 lần đặt nút phủ, 0 lần đếm
// nào chạy. Bộ phân giải đi từ thanh nhập trả
// về MỘT Ô NHẬP KHÁC luôn trống. Nay bỏ so địa
// chỉ: đối tượng của thông báo là UITextView
// NẰM TRONG cây view của đoạn chat đang mở
// (leo superview tới vc.view) thì nhận CHÍNH
// NÓ làm ô nhập (cất vào gCDTextView) rồi chạy
// đường cũ; đặt nút phủ ưu tiên ô gõ thật đó —
// thanh dò được mà không chứa nó thì leo cây
// tổ tiên của ô gõ thật tới khung có nút gửi.
// Kèm log chẩn đoán (tối đa 3 lần/phiên) nêu
// tên lớp của ô mồi khi ô tìm theo thanh khác
// ô gõ thật. (2) MỜ DANH SÁCH — THỬ cachedItem
// TRƯỚC TIÊN: dump biến 1.4.37 cho thấy cả ba
// lớp ô đều treo sẵn biến/thuộc tính cachedItem
// mà bộ phân giải chưa từng hỏi; nay nó đứng
// ĐẦU danh sách selector — trúng thì dump lớp
// của đối tượng + trích mã đoạn + ghi đường
// thắng chạy nguyên như cũ. (3) DÒ ACTION-SHEET
// — NHẬN ĐÚNG MÃ HOÁ ĐÃ ĐO: móc
// presentViewController trên InboxViewController
// bị chính luật hình dạng của 1.4.37 chặn vì mã
// hoá thật trên máy là v36@0:8@16B24@?28 (bản
// trước đòi v40@0:8@16B24@?32); nay nhận đúng
// mã hoá đã đo, lệch vẫn chỉ ghi log không gắn.
//
// 1.4.37 — NĂM VIỆC TỪ LOG TEST 1.4.36 (anh chốt
// gói 2026-12-05): (1) TRỊ DỨT ĐIỂM BẢNG TỰ KÍCH
// HOẠT — lỗi đã kết án bằng log: bảng đang mở mà
// tai nghe ấn-giữ ở lớp cửa sổ vẫn NHẬN chạm ngay
// trên bảng (điểm (140,781) và (333,761), trúng
// dải thanh tab) rồi hiện bảng LẦN HAI từ
// InboxViewController trong khi bản đầu còn chưa
// đóng → bảng nhảy sai chỗ, tắt không được, phải
// thoát app. Nay có cờ "bảng đang hiện" + gốc
// view của bảng: bộ lọc chạm của ấn-giữ tab loại
// MỌI chạm khi bảng đang hiện (cả tai nghe lớp
// ngoài lẫn tai nghe trên thanh tab — tai này
// nay cũng qua delegate), ZUSPresentPanel chặn
// mở trùng ở mọi đường vào, viewDidDisappear
// của bảng tắt cờ khi bảng đóng thật, và đóng
// bảng từ nay CÓ log (bản cũ đóng không ghi gì).
// (2) SĂN MÔ HÌNH Ô DANH SÁCH: log 1.4.36 — dò
// thì thành công (InboxViewController,
// UICollectionView, 9 ô) nhưng MỌI selector mô
// hình đều trượt trên cả ba lớp ô (UXInboxMessageCell
// / UXInboxAvatarGroupMessageCell /
// UXInboxZinstantCell, mỗi ô treo một
// InboxListItem), móc layoutSubviews không bao
// giờ được gắn, 0 lớp phủ. Nay: dump TÊN biến/
// thuộc tính của ba lớp ô + InboxListItem (mỗi
// lớp một lần mỗi phiên); bộ phân giải DÙNG
// CHUNG hỏi cả ô lẫn InboxListItem bằng 10
// selector có kiểm tra mã hoá (thêm viewModel /
// conversation / thread / inboxItem), đường
// thắng được chốt để thử trước và ghi log kèm
// mã đoạn trích được; móc layoutSubviews gắn
// lên MỌI lớp ô đã thấy (tối đa 3 lớp, orig
// riêng từng lớp, thân áp mờ tách dùng chung
// giữ nguyên từng dòng) và phân giải lại ở mỗi
// lần xếp bố cục. (3) DÒ ACTION-SHEET của màn
// hình danh sách (CHỈ GHI LOG): dò 1.4.36 đã
// loại menu ngữ cảnh UIKit gốc; nay móc
// presentViewController RIÊNG trên lớp
// InboxViewController (hiện UIAlertController
// thì ghi title/message/kiểu/tựa mọi nút) và
// móc cửa showChatLabelSettingActionSheetWithLog:
// (ghi lần gọi + tham số BOOL) — cả hai kiểm
// tra mã hoá trước khi gắn, lệch là không gắn.
// (4) ĐẾM NGƯỢC — MỞ RỘNG DÒ Ô NHẬP: bộ quan
// sát toàn cục của 1.4.35 lắp đủ hai phiên mà 0
// dòng bắn dù anh gõ thật. Nay nghe thêm kênh
// đổi chữ của UITextField chung một đường xử
// lý, và 6 lần nổ đầu của CẢ HAI kênh đều ghi
// NGUYÊN TRẠNG trước mọi cổng (tên thông báo,
// lớp của đối tượng, trạng thái cổng, có khớp
// ô nhập của đoạn đang mở hay không). Ô nhập
// nếu là UITextField thì vòng này vẫn chỉ dò —
// bộ máy đặt nút phủ/bắt giữ theo UITextView.
// (5) DÒ DANH SÁCH — DỪNG IM LẶNG: hai pass
// %ctor chạy đua, bản 1.4.36 một pass dò thành
// công còn pass kia vẫn chạy hết 10 lần rồi in
// dòng "nằm im" như thể tính năng chết. Nay
// pass nào thấy cờ dò-xong đã bật thì dừng im
// lặng (chỉ lắp móc nếu thiếu); dòng kết thất
// bại chỉ in khi cờ vẫn chưa bật ở cuối pass.
//
// 1.4.36 — SỬA LỖI BIÊN DỊCH CỦA 1.4.35: dòng lấy
// visibleCells trong đường dò danh sách gộp 2 kiểu mảng
// (UITableView/UICollectionView) bằng toán tử 3 ngôi bị
// -Werror chặn ("incompatible operand types") — tách
// thành 2 lệnh gán if/else. KHÔNG đổi tính năng.
//
// 1.4.35 — SÁU VIỆC TỪ LOG TEST 1.4.34 + Ý ANH
// (anh chốt gói 2026-12-05): (1) THÔNG BÁO CẬP
// NHẬT ZALO: bản cũ chỉ hiện popup khi bấm kiểm tra
// trong bảng — mở Zalo thì mốc 24 giờ chặn lượt kiểm
// tra mà không ghi log. Nay kết quả "có bản mới" được
// LƯU (khoá updCache: bản store + ngày phát hành);
// kiểm tra ra "đã mới nhất" thì xoá lưu. Ở mốc +7s
// trong %ctor, TRƯỚC và bất kể lượt kiểm tra mạng,
// ZUSUpdatePresentFromCache hiện lại popup từ bản
// lưu (trừ khi đã snooze bản đó) và ghi log quyết
// định mỗi lần mở. Phần hiện popup tách thành
// ZUSUpdatePresentPopup dùng chung hai đường; kiểm
// tra mạng + mốc 24 giờ của FIX-A giữ nguyên.
// (2) VIẾT-LẠI ỔN ĐỊNH: sổ mã đã xử lý trong phiên —
// tin thu hồi bị Zalo đồng bộ bắn lại cùng một lệnh
// thì bỏ qua hẳn (không ghi lại, không gọi gốc);
// chỉ ghi lại chữ + ép tính lại kích thước khi chữ
// thật sự đổi. Hết cảnh bong bóng "nhảy tùm lum" do
// một mã bị viết-lại 3 lần trong một phiên.
// (3) KHOÁ GỬI — MỞ TẠM BẰNG THEO DÕI CHẠM: bộ
// nhận diện ấn giữ 2 giây không bao giờ kích hoạt
// được trên máy anh (0 dòng "đã mở tạm" qua hai
// bản). Lớp phủ nay là UIControl: chạm xuống bắt
// đầu đếm 2 giây (NSTimer), nhấc tay huỷ, đủ giờ
// thì gỡ phủ + mở tạm như thiết kế cũ; mọi chạm đều
// ghi log. (4) GỠ LÀM MỜ TRONG ĐOẠN CHAT theo chốt
// của anh ("chỉ che mờ ở ngoài thôi") — ba vòng
// thua vì đánh nhau với tái dùng ô + tự xếp bố cục
// lúc hiện tin. Công tắc tổng, sổ uid, cờ blurchat
// theo đoạn và hàng trong bảng GIỮ NGUYÊN cho làm
// mờ ở danh sách (F4 dùng chung). (5) DANH SÁCH:
// (a) dò v3 — duyệt MỌI tab, mở gói điều hướng,
// ghi chuỗi lớp VC + mỗi VC có UITableView hay
// UICollectionView hay không; hụt thì dòng kết in
// kèm chuỗi VC lần cuối (hết log cụt); (b) cửa
// chạm menu didTapAtItemType: có luật hình dạng
// RIÊNG (void + object + số nguyên) — mã hoá đúng
// chuẩn v32@0:8@16q24 của 1.4.34 bị luật cũ (áp
// nhầm khuôn cửa parse, đòi 5 tham số) loại oan;
// (c) dò cửa menu của màn hình danh sách (chỉ ghi
// log): method longPress/actionSheet/contextMenu
// của lớp màn hình + đường menu ngữ cảnh UIKit gốc.
// (6) ĐẾM NGƯỢC — BỘ KÍCH HOẠT TOÀN CỤC: bộ quan
// sát "vũ trang theo ô nhập" của FIX-E không bắn
// phát nào trong hai bản (anh gõ thật vẫn im). Nay
// MỘT bộ quan sát duy nhất nghe thông báo đổi chữ
// của mọi ô nhập (object=nil), lắp một lần ở %ctor;
// lúc sự kiện nổ mới phân giải ô nhập của đoạn đang
// mở bằng bộ máy sẵn có rồi đối chiếu — phải ô đó
// mới dò cây nút + đặt nút phủ như cũ.
//
// 1.4.34 — MỜ DANH SÁCH HOÀN THIỆN + MỤC MENU
// ẤN GIỮ (anh chốt 2026-12-04): (1) ÁP MỜ: móc
// layoutSubviews của ô danh sách nay nhận chỉ định
// từ cả hai sổ như trong đoạn chat — sổ uid người
// chỉ định (đoạn 1-1) hoặc cờ blurchat theo đoạn
// (nhóm); cổng tắt hoặc ô không trích được mã đoạn
// thì gỡ lớp mờ cũ (hết mờ thừa khi tái dùng ô);
// lớp mờ nới nhẹ quanh nhãn xem trước; log quyết
// định đủ hai phía (phủ mờ kèm khung / không chỉ
// định), mỗi phía tối đa 10 lần đầu mỗi phiên.
// (2) MENU ẤN GIỮ: dò một lần mỗi phiên các cửa
// ContextViewModels của ContextMenuHelper (tên +
// mã hoá), gắn móc các cửa đạt kiểm tra hình dạng
// lúc chạy (khuôn cửa chat của Anonymous — bài học
// #54) để thêm mục "Làm mờ dòng này" / "Bỏ làm mờ"
// vào menu ấn giữ sẵn của Zalo ở danh sách; chạm
// dẫn qua cửa didTapAtItemType: của MenuButton
// (menuType riêng 99073, chuỗi orig với
// Anonymous), ghi chỉ định vào đúng hai sổ rồi
// áp/gỡ mờ NGAY trên các ô đang hiện — mờ liền /
// bỏ mờ liền như anh chốt. Ngoài vùng F4 (móc
// layoutSubviews + khối menu mới) + 1 dòng mô tả
// ở bảng + các dòng phiên bản, mọi thay đổi đều
// là CHÈN THÊM trên bộ 1.4.33 (bản phát hành lại
// đã gồm icon thương hiệu Anonymous mới);
// ZUSAssets.h và 3 module giữ nguyên từng byte.
//
// 1.4.33 — SÁU SỬA TỪ LOG TEST 1.4.32 (anh chốt
// 2026-12-04): (FIX-A) thông báo cập nhật Zalo so nhầm
// dạng phiên bản: Zalo báo bản cài ở dạng nén
// "261102.1" còn App Store dùng dạng chấm "26.11.02.1"
// nên kết luận nhầm "đã mới nhất" — nay nắn dạng nén về
// dạng chấm trước khi so, và chỉ đốt lượt kiểm tra 24
// giờ sau khi đã lấy + đọc được dữ liệu thật (lỗi mạng
// thì lần mở sau tự thử lại). (FIX-B) làm mờ: bộ chọn
// bong bóng v3 neo theo nhãn chữ của tin rồi leo lên
// view cha ôm sát nhãn (1.4.30 trúng avatar — nhỏ quá;
// 1.4.32 trúng khung chứa cả ô — to quá). (FIX-C) mờ
// danh sách: đường dò đổi qua thanh tab (gốc cửa sổ /
// delegate của thanh tab) thay đường quét cây VC không
// bao giờ tới được Inbox ở 1.4.32. (FIX-D) khoá gửi:
// hàm áp khoá nay ghi log từng thành phần của cổng khi
// chưa phủ được (trước thoát im lặng). (FIX-E) đếm
// ngược: vòng dò nút chạy theo sự kiện đổi chữ — có chữ
// mới dò + đặt phủ, và dòng "nút gửi được chọn" chỉ ghi
// ở trạng thái có chữ. (FIX-F) viết-lại: hàm lấy mã tin
// nay bóc vỏ object bọc MessageId qua bộ bóc vỏ của kho
// (bản cũ chỉ nhận NSString/NSNumber nên mã luôn nil —
// cả lớp viết-lại nằm im từ 1.4.26 dù cửa thu hồi đã
// chạy 14 lần ở 1.4.32), kèm đọc cờ tự thu hồi ở cả hai
// cách viết ivar và log chẩn đoán khi không bóc được
// mã. Ngoài các điểm sửa kể trên, mọi thay đổi đều là
// CHÈN THÊM trên bộ 1.4.32 — bằng chứng diff kèm khi
// giao.
//
// 1.4.32 — SỬA LỖI BUILD của 1.4.31: hai dòng đệm
// icon của nút phủ đếm ngược (imageEdgeInsets và
// titleEdgeInsets, thêm cho icon đồng hồ cát) là API
// Apple đã bỏ từ iOS 15 — SDK mới + -Werror biến
// thành lỗi cứng, build 1.4.31 chết đúng 2 dòng này
// (mọi file còn lại biên dịch sạch). Bỏ 2 dòng đệm:
// bố cục mặc định của UIButton tự xếp icon trước +
// số giây sau, hiển thị không đổi. Ngoài 2 dòng đó
// và các dòng phiên bản, không đổi dòng code nào so
// với 1.4.31 (icon Anonymous mới anh duyệt đã nằm
// trong bản 1.4.31 phát hành lại).
//
// 1.4.31 — SỬA 3 LỖI TỪ LOG TEST 1.4.30 + 3 VIỆC MỚI
// (anh chốt 2026-12-04): (FIX-1) khoá gửi nhầm: ấn giữ
// 2 giây mở khoá không còn bị tai nghe ấn-giữ thanh tab
// cướp chạm bật bảng ZUS — tai nghe lớp ngoài nay bỏ qua
// mọi chạm nằm trong thanh nhập đoạn chat. (FIX-2) làm
// mờ: bộ chọn bong bóng quét đệ quy cả cây view của ô
// tin, tránh trúng avatar như bản cũ (log 1.4.30: chọn
// phải ZAvatarView 24x24 nên tin không mờ). (FIX-3) sổ
// uid làm mờ chỉ ghi ở đoạn 1-1 đúng người — hết nhiễm
// uid lạ khi chuyển đoạn nhanh/xem nhóm. (F3) đếm
// ngược: chọn thời gian bằng bảng chọn 5/10/15/30/60
// thay vòng chạm-để-đổi; bộ tìm nút gửi viết lại — loại
// PromoteButton (bản cũ bám nhầm nút này nên nút phủ
// không bao giờ đặt được), kèm log dò cây nút trong
// thanh nhập và targets/actions của nút được chọn; nút
// phủ khi đếm hiện icon đồng hồ cát trắng kèm số giây,
// hết giờ/huỷ là xoá sạch. (F4) làm mờ thêm ở DANH
// SÁCH đoạn chat: dò cấu trúc ô của InboxViewController
// rồi phủ mờ nhãn xem trước của người được chỉ định
// (cùng công tắc + cùng sổ uid, không thêm công tắc).
// (F5) THÔNG BÁO CẬP NHẬT ZALO: mỗi ngày tự kiểm tra
// một lần khi mở Zalo (mục "Cập nhật Zalo" trong bảng,
// mặc định BẬT, có nút kiểm tra ngay) — có bản Zalo
// mới là hiện thông báo ngay trong Zalo kèm ngày phát
// hành; "Để sau" là không nhắc lại bản đó. Ngoài các
// điểm sửa kể trên, mọi thay đổi đều là CHÈN THÊM trên
// bộ 1.4.30 — bằng chứng diff kèm khi giao.
//
// 1.4.30 — SỬA LỖI BUILD của 1.4.29: ZUSAnon.m gọi
// ZUSAnonEditedCount() trước điểm định nghĩa mà thiếu
// khai báo trước (lỗi của phần log chẩn đoán 1.4.28, tới
// bản này mới lộ vì 1.4.28 chưa từng build riêng). Thêm
// đúng 1 dòng khai báo trước trong ZUSAnon.m; ngoài các
// dòng phiên bản, không đổi dòng code nào so với 1.4.29
// — 3 tính năng mới giữ nguyên.
//
// 1.4.29 — BA TÍNH NĂNG MỚI (anh chốt 2026-12-04, mỗi
// cái một công tắc riêng, mặc định TẮT hết): (F1) khoá gửi
// nhầm — đoạn được chỉ định bị phủ kín thanh nhập, ấn giữ
// 2 giây mở tạm cho lần vào; (F2) làm mờ tin nhắn người chỉ
// định — móc riêng trên ALChatTableItemCell (chuỗi orig với
// lớp viết-lại), mờ đúng bong bóng (tên/avatar vẫn rõ),
// chạm vào lớp mờ thì Face ID mới cho đọc, uid người kia
// được ghi nhận từ đoạn chỉ định để áp dụng cả ở nhóm; (F3)
// gửi đếm ngược — nút phủ trong suốt đè lên nút gửi thật:
// chạm gửi là tin bị giữ, nút hiện số giây đếm ngược (5/10/
// 15/30/60 giây, đặt trong bảng), chạm lần nữa để huỷ lấy
// lại chữ, hết giờ tự bấm nút gửi thật; tin đang giữ được
// cất vào prefs nên app chết giữa chừng cũng không mất chữ.
// Cả ba vùng đều CHÈN THÊM trên bộ 1.4.28 — không sửa một
// dòng hành vi nào (bằng chứng diff kèm khi giao).
// 1.4.28 — SỬA GỐC 4 ĐIỂM theo log máy anh 2026-12-03
// 18:14 (anh chốt "sửa gốc cả 4 điểm như em phân tích"):
// (1) Kho Giọng: bỏ cổng tắt ở tầng lắp trong ZUSVoice.m
// — module nay lắp vô điều kiện như 3 module còn lại,
// công tắc chỉ xét theo từng sự kiện (bản 1.4.26/27 lắp
// lúc mở app khi khoá còn mặc định tắt nên móc không bao
// giờ được lắp, module không có nổi một dòng log); (2)
// Anonymous: thêm log chẩn đoán ở đường menu ấn-giữ (10
// lần đầu), điểm chạm mục, mở trình sửa và lưu bản sửa —
// bản cũ im lặng ở các điểm này nên log không kết tội
// được đường menu; (3) viết-lại: móc
// updateUndoMessageContent: ghi 8 lần chạy đầu BẤT KỂ
// công tắc, kèm trạng thái cổng — hết điểm mù "cửa không
// chạy" hay "chạy mà công tắc tắt"; (4) kho: bóc vỏ mã
// định danh của entity (messageId là object bọc class
// MessageId trên Zalo 26.11) + thử thêm globalId/
// clientId — khoá chống trùng nay dùng được mã tin thật.
// Mọi sửa đổi ở Tweak.x đều là CHÈN THÊM (trừ dòng phiên
// bản); phần thay thế chỉ nằm trong 2 file module mới.
//
// 1.4.27 — SỬA LỖI BUILD của 1.4.26 (log build của anh
// 2026-12-03): ZUSModBridge.h khai báo hai hàm cầu nối
// ZUSModPref/ZUSModSetPref bằng "nullable" TIỀN TỐ — dạng
// này không hợp lệ cho hàm C thuần (đúng bài học #48 đã có:
// phải dùng hậu tố _Nullable sau kiểu; phần định nghĩa trong
// Tweak.x vốn đã đúng hậu tố, chỉ header lệch). Sửa 2 dòng
// trong header về dạng hậu tố, khớp định nghĩa. Mọi lỗi còn
// lại trong log đều là hệ quả của 2 dòng này (hàm không khai
// báo được nên nơi gọi báo undeclared). Ngoài điểm này,
// không đổi bất kỳ dòng code nào so với 1.4.26.
//
// 1.4.26 — GỘP 4 KHỐI ZOLARK (anh chốt 2026-12-03 "gộp cả 4
// khối luôn", làm trên bộ 1.4.24 + phần dò của 1.4.25): (1)
// lớp chống thu hồi VIẾT-LẠI trong Tweak.x (móc đích danh 4
// cửa phía ZolaRK, kiểm tra chữ ký trước khi móc, công tắc
// riêng mặc định tắt); (2) Kho Giọng — file module
// ZUSVoice.m; (3) Anonymous — ZUSAnon.m; (4) AI tự trả lời
// — ZUSAIR.m. Ba module nối vào lõi qua ZUSModBridge.h
// (công tắc RAM + ZUSLog + prefs chung). Chữa kho: capture
// nay đọc entity để lấp mã tin/chữ gốc/mã người gửi còn
// trống. Bỏ hẳn phần dịch tiếng Trung của ZolaRK. Toàn bộ
// code 1.4.24 giữ nguyên — xem bằng chứng diff khi giao.
//
// 1.4.25 — VÒNG DÒ GỘP ZOLARK (anh chốt 2026-12-03, làm
// trên bộ 1.4.24): vòng đầu của kế hoạch gộp các cơ chế lấy
// được từ ZolaRK vào ZUS (chống thu hồi viết-lại, Kho Giọng,
// Anonymous, AI tự trả lời — bỏ hẳn phần dịch tiếng Trung).
// Bản này CHỈ DÒ, không đổi hành vi: (1) kiểm tra tồn tại
// các cửa phía ZolaRK trên Zalo 26.11 của máy anh —
// UndoChatProcessor.updateUndoMessageContent: (cửa viết-lại
// chính), ALFileTableItemCell.deleteFileForChat:,
// BaseChatTVC.provider:didUndoItem:replaceByNewItem:,
// ALChatTableItemCell.displayTalkTableItem:... — kèm mã
// hoá kiểu; (2) với 4 lần cất kho đầu mỗi phiên, dump
// ENTITY đi cùng item (item.chatEntity) TRƯỚC bước khử
// trùng — các trường messageId/message/originTextRecallMsg/
// mediatype/mediaId + ivar _isRecallDelByMySelf + dump sâu
// toàn chuỗi lớp cha của entity; (3) ghi log kết quả TỪNG
// lần cất kho trong 12 lần đầu mỗi phiên (CẤT MỚI / TRÙNG
// kèm khoá / RỖNG) — bịt điểm mù đã nuốt mất lần thu hồi ở
// chat Hạnh trong log 1.4.24. Mọi cơ chế cũ giữ nguyên.
//
// 1.4.24 — BẢN SỬA VĂNG (anh chốt 2026-12-02, làm trên bộ
// 1.4.23): sửa lỗi Zalo văng ~7 giây sau khi mở ở 1.4.23.
// Nguyên nhân (bằng chứng .ips Zalo-2026-12-02-132003.ips +
// log 2 phiên): lệnh cất parser trong móc chung chạy cho MỌI
// cửa thu hồi bị chặn, trong khi cửa
// ChatEntity.preprocessMessageUndo có 0 tham số (v16@0:8) —
// a1 là rác thanh ghi; từ điển retain địa chỉ rác →
// EXC_BAD_ACCESS trên luồng GroupChatProcessor. Sửa: chỉ
// cất parser khi selector đúng là updateUndoWithParser:
// (cửa có parser thật, v24@0:8@16). Ngoài điểm này, mọi cơ
// chế giữ nguyên so với 1.4.23 (dump sâu kho + móc socket).
//
// 1.4.23 — BẢN DÒ KHO THU HỒI (anh chốt 2026-12-02, làm
// trên bộ 1.4.22): dump SÂU cho vụ định danh kho — với 3 tin
// thu hồi MỚI đầu tiên mỗi phiên (chung ngân sách với dump
// 1.4.6, nằm sau bước khử trùng nên vòng đồng bộ không đốt
// lượt), ghi vào log toàn bộ chuỗi lớp cha của đối tượng tin
// (thuộc tính + ivar + giá trị từng tầng) kèm đối tượng
// parser của lệnh thu hồi (móc chung cất cặp item→parser,
// ZUSVaultCapture lấy ra dùng ngay trong cùng lượt gọi).
// Hai nơi dữ kiện người gửi/đoạn chat có thể nằm mà máy
// trích xuất hiện tại chưa soi tới. Chỉ ghi log, không đổi
// hành vi chặn/cất kho. Kèm nguyên bản vá mở app chậm
// 1.4.22 (gỡ hai lưới quét + móc thẳng tầng socket).
//
// 1.4.22 — BẢN VÁ MỞ APP CHẬM (anh chốt 2026-12-02, làm
// trên bộ 1.4.21): GỠ SẠCH hai lưới quét rộng của 1.4.20 +
// 1.4.21 — log máy thật đo được chúng ngốn ~30 giây luồng
// giao diện mỗi lần mở Zalo (anh báo mở app chậm, mở đoạn
// chat ~5 giây). Thay bằng 5 móc log-only đích danh vào
// tầng socket (UXSocket.sendElement:/sendAuthElement:,
// UXAsyncSocket.resendChatElement:, ZWebSocket
// .sendReq:completionBlock:, HttpSendMsgManager.SendMsg:)
// — các nghi phạm lưới gửi đã lộ; lắp ngay, không quét.
// Mọi cơ chế còn lại giữ nguyên so với 1.4.21.
//
// 1.4.21 — BẢN DÒ CỬA GỬI TIN (anh chốt 2026-12-02, làm
// trên bộ 1.4.20, chỉ THÊM một vùng dò mới): lưới dò đường
// gửi tin log-only cùng khuôn hai lưới trước — chuẩn bị cho
// tính năng "gửi đếm ngược" (giữ tin theo thời gian tự chọn
// tối đa 1 phút, ấn lại nút gửi là huỷ). Chưa giữ/chặn tin
// nào; lưới presence của 1.4.20 vẫn chạy nguyên.
//
// 1.4.20 — BẢN DÒ TRẠNG THÁI ONLINE (anh chốt 2026-12-02,
// làm trên bộ 1.4.19, chỉ THÊM một vùng dò mới): lưới dò
// presence log-only nhân bản khuôn lưới gọi 1.4.5 — quét các
// hàm khả nghi báo hiện diện trong image Zalo, gắn móc ghi
// log cho qua nguyên vẹn, kèm hai mốc vòng đời app; chưa
// chặn bất cứ thứ gì. Mục tiêu: ra bản đồ đường báo "Đang
// hoạt động / vừa truy cập" để bản sau chặn một chiều.
//
// 1.4.19 — SỬA NÚT MẮT CHUI VÙNG CHẾT (anh báo 2026-12-02,
// làm trên bộ hoàn chỉnh 1.4.18, chỉ đụng vùng nút mắt):
// bản 1.4.18 kẹp nút theo mép khung chat nên kéo lên đỉnh là
// nút chui sau thanh tiêu đề (máy anh đã lưu y=0.032) — không
// thấy, không túm lại được. Bản này: kẹp cả lúc kéo lẫn lúc
// khôi phục theo VÙNG AN TOÀN (dưới thanh tiêu đề, trên thanh
// nhập); vị trí đã lưu nằm ngoài vùng an toàn thì tự kéo về
// chỗ thấy được; thêm dòng "Đặt lại vị trí nút mắt" trong
// bảng (xoá vị trí đã lưu, nút về chỗ mặc định).
//
// 1.4.18 — NÚT MẮT MỚI + KÉO THẢ (anh chốt 2026-11-28,
// làm trên bộ chuẩn 1.4.17, chỉ đụng vùng nút trong chat):
// thay hình nút mở bảng bằng con mắt tím vũ trụ anh duyệt
// (bản cũ cắt từ logo bị dính một mảnh chữ trắng); nút kéo
// thả được — chạm nhẹ vẫn mở bảng, kéo thật (quá 8pt) thì
// di chuyển tự do trong khung chat có chặn mép, thả ra
// dính mép trái/phải gần nhất và lưu vị trí cho mọi đoạn
// chat. Kèm cập nhật mô tả trong control + README.
//
// 1.4.17 — BẢN CHUẨN 1.4.10 + MỘT CHỈNH NHỎ (anh chốt
// 2026-11-28 sau khi khép các nhánh thử 1.4.11–1.4.16):
// cây nguồn quay về đúng 1.4.10, chỉ thay hai mốc hẹn áp
// ẩn tab +9s/+26s trong %ctor bằng chuỗi thử lại mỗi 0,5
// giây (0,5 -> 5 giây, rồi +7/+9/+26) để tab thừa chỉ còn
// hiện trong vòng ~nửa giây sau khi thanh tab dựng xong
// thay vì ~9 giây. Mọi cơ chế khác — kể cả cách ẩn tab
// bằng lọc danh sách của 1.4.10 — giữ nguyên từng dòng;
// kèm mục mô tả tương thích trong control + README.
//
// 1.4.10 — NỀN CHÒM SAO DỊU LẠI + THẺ ĐẶC HƠN (anh chốt
// phương án C 2026-11-28, giữ nguyên bộ code chuẩn 1.4.9):
// anh nhìn kỹ thấy chòm sao của 12 cung như in đè lên nội
// dung — rà code thì lớp nền nằm đúng dưới bảng, thủ phạm
// là thẻ tối của 24 bộ trong suốt 92% (trắng alpha 0.08
// như Cinematic) nên sao sáng xuyên thẻ giành sáng với
// chữ. Bản này: (1) thẻ tối của 24 bộ đặc lên trắng alpha
// 0.30; (2) chòm sao dịu đi — đường nối 45%→25%, lõi sao
// trắng 92%→55%, quầng sao 22%→14%, sao điểm nền tối đa
// 45%→30%, sao chính nhỏ lại (4.0→3.4). Bộ Cinematic và
// mọi thứ ngoài vùng theme/nền zodiac giữ nguyên.
//
// 1.4.9 — 24 BỘ MÀU CON GIÁP + CUNG HOÀNG ĐẠO (anh chốt
// 2026-11-28, giữ nguyên bộ code chuẩn 1.4.8 — chỉ đụng vùng
// theme/bảng): mục Bộ màu thêm 12 bộ con giáp (preset 4–15) và
// 12 bộ cung hoàng đạo (preset 16–27), mỗi bộ một bảng 4 màu
// riêng + một biểu tượng riêng không bộ nào trùng bộ nào (chữ
// Hán của con giáp / ký hiệu chiêm tinh của cung, đúng minh hoạ
// anh duyệt). Hai nhóm GẬP mặc định, chạm dòng nhóm mới xổ
// xuống; dòng nhóm hiện bộ đang chọn của nhóm. Mỗi bộ có NỀN
// riêng vẽ lúc chạy (không thêm asset nào): con giáp = chữ
// biểu tượng mờ khổ lớn sau các thẻ, cung hoàng đạo = đúng
// hình nối sao của chòm sao đó theo các sao chính. 4 bộ cơ
// bản giữ nguyên chấm màu như bản chuẩn.
//
// 1.4.8 — GÓI SỬA GIAO DIỆN + CHẨN ĐOÁN THEME (anh chốt 2026-11-28,
// giữ nguyên bộ code chuẩn 1.4.7): (1) THANH TRẠNG THÁI THEO THEME
// — bảng nay khai preferredStatusBarStyle theo độ sáng nền theme
// (tối → chữ trắng, sáng → chữ đen) và trình bày toàn màn hình +
// nắm quyền trạng thái; trước đây bảng không khai gì nên chữ tối
// chìm vào nền theme Tối như mất cả hàng. (2) TỰ CHỌN TỪNG PHẦN:
// phần chưa từng lưu màu riêng được gieo bằng màu bộ đang xem —
// chỉnh một phần không còn làm các phần khác nhảy về mặc định; lần
// đầu vào bộ Tự chọn cũng gieo từ bộ đang xem. (3) ẨN TAB HẾT CHỚP
// LÚC MỞ LẠNH: móc setViewControllers: của thanh tab chính, lọc
// tab thừa TRƯỚC khi danh sách tới hàm gốc (đường áp cũ chỉ chạy
// lúc nạp cài đặt + hẹn +9s/+26s nên tab hiện nguyên rồi mới ẩn).
// (4) CHẨN ĐOÁN BỘ MÀU: anh báo "chạm bộ nào không đổi bộ đó" —
// toàn bộ đường chạm → ghi → đọc lại → dựng lại đã rà từng mắt
// xích đều thông trên code, log cũ lại không có dòng nào ở điểm
// chạm; bản này gắn log tại điểm chạm (giá trị ghi + đọc lại +
// preset thực áp) để một lần chạm của anh chỉ đích danh mắt gãy.
//
// 1.4.7 — XÁC NHẬN GỌI: GẮN CỔNG VÀO CỬA GỌI THẬT (anh chốt
// 2026-11-27 sau test 1.4.5, giữ nguyên bộ code chuẩn 1.4.6 — chỉ
// đụng mục Cuộc gọi): log máy anh chỉ đích danh cửa gọi đi thật là
// ZLCallManager.callWithUserId:withCallType:withSource: (3 tham
// số, chạy đầu tiên khi bấm gọi). Bản này: (1) cổng typed 3 tham
// số ZUSConfirmHook3 lắp thẳng vào cửa thật, kiểm chữ ký lúc lắp —
// popup hiện trên màn hình chat TRƯỚC khi cuộc gọi xảy ra, anh
// bấm Gọi mới cho hàm gốc chạy; (2) gỡ vai trò cổng của móc
// CallKit (chặng sau của đường gọi, giữ nó làm popup hiện muộn
// sau màn hình gọi như anh gặp ở 1.4.5) — nó trở lại làm móc dò
// trong lưới; (3) lưới nhận thêm dạng cổng 3 tham số (@,số,số) và
// siết: hàm dựng giao diện (add/layout/section) chỉ gắn dò. Kho
// thu hồi của 1.4.6 giữ nguyên từng dòng.
//
// 1.4.6 — KHO THU HỒI ĐẦY ĐỦ TÊN (anh chốt 2026-11-27, giữ nguyên
// bộ code chuẩn 1.4.5 — chỉ đụng mục Kho thu hồi): log máy anh cho
// thấy lưới khoá đoán cũ trích ra cả ba trường đều TRỐNG (đoạn,
// người gửi, mã đoạn) nên thẻ kho chỉ còn nội dung + link. Bản này:
// (1) lưới khoá RỘNG trên item + các object lồng một cấp để trích
// mã người gửi (lưu riêng 'suid'), mã đoạn, tên nhóm, bằng chứng
// nhóm/cá nhân (khoá isGroup, khoá groupName) — lưu thêm 'gtype';
// (2) thẻ kho tra bổ sung tên theo mã trong DANH BẠ (đường
// BuddyEntity đã kiểm chứng 266 bạn): mã người gửi → tên người
// gửi, mã đoạn 1-1 → tên đối tác + nhãn Cá nhân; dòng phụ hiện
// nhãn Nhóm/Cá nhân kèm tên đoạn; (3) dump cấu trúc THẬT của item
// bị thu hồi (3 lần đầu mỗi phiên, tiền tố "kho dump #") để nếu
// lưới khoá vẫn trượt trường nào thì log chỉ đích danh thuộc tính
// thật cho vòng nối tiếp. Mọi phần ngoài Kho thu hồi không đổi.
//
// 1.4.5 — SỬA XÁC NHẬN TRƯỚC KHI GỌI: TRỎ CỔNG POPUP SANG LƯỚI
// CỬA GỌI THẬT (anh chốt làm trước 2026-11-27, giữ nguyên bộ code
// chuẩn 1.4.4 — chỉ đụng mục Cuộc gọi): chẩn đoán từ log 4 ngày cho
// thấy 4 móc thẳng cũ chưa từng bắt được cuộc gọi nào (các hàm đó
// là đường cũ của Zalo 26.x, nút gọi không đi qua nữa). Bản này:
// (1) trải lưới lên mọi hàm khả nghi là điểm bắt đầu cuộc gọi đi
// trong các lớp image Zalo có tên chứa "call" — chữ ký khớp dạng
// cổng thì gắn CỔNG xác nhận (popup chạy ngay), lạ nhưng an toàn
// thì gắn DÒ ghi log; (2) thêm móc typed riêng cho dạng
// (q,q,B,block) của CallKitFlowManager.startCallId:partnerID:
// hasVideo:completion: — cửa xin CallKit bắt đầu cuộc gọi đi, ứng
// viên mạnh nhất từ dump class 25/11; (3) cờ chống chồng popup:
// một cổng đang giữ thì các cổng khác cho qua thẳng. Popup, cơ chế
// giữ/gọi tiếp và 4 móc thẳng cũ giữ nguyên; mọi phần ngoài mục
// Cuộc gọi không đổi một dòng so với 1.4.4.
//
// 1.4.4 — SỬA VỤ "ĐÃ NHẬN": THẢ CỬA seenTime (anh chốt 2026-11-27
// sau khi bằng chứng chốt hạ ở vòng 1.4.3): cửa seenTime không chặn
// bất kỳ lần gọi nào nữa — cho qua 100%, chỉ ghi bằng chứng (40 lần
// đầu + mọi lần status>=3) y như cửa Inbox ở 1.4.2. Bằng chứng: mỗi
// lần anh gửi tin, cửa này được gọi với status=3 và seenTime bằng
// đúng mốc giờ của tin vừa gửi — đó là cập nhật ĐÃ NHẬN của tin anh
// gửi, và quy tắc cũ (seenTime>0 thì chặn) đã nuốt hết nên máy anh
// kẹt "Đã gửi" trong khi PC hiện "Đã nhận". Cửa này chỉ áp trạng
// thái vào hồ sơ cục bộ trên máy anh, không báo cáo ra ngoài — các
// cửa báo cáo phía tin đến (send…DeliveredMessages, sendSeen…,
// addChatSeen…) và cửa giảm số chưa đọc giữ nguyên từng dòng, nên
// bên kia vẫn không biết anh đã nhận/đã xem như trước. Kèm theo: gỡ
// dàn ghi log "dò đường 3" của 1.4.3 (đã hết việc — các móc chung
// trở lại nguyên dạng 1.4.2); bộ icon hết trùng của 1.4.3 giữ
// nguyên; mọi phần còn lại giữ nguyên bộ 1.4.3/1.4.2.
//
// 1.4.3 — DÒ ĐƯỜNG THỨ BA + HẾT TRÙNG ICON (anh chốt gộp 2026-11-27,
// dựng trên bộ 1.4.2 — giữ nguyên toàn bộ code đang chuẩn của 1.4.2,
// chỉ thêm/gán lại đúng hai phần này):
// (1) Dò đường 3: log 1.4.2 chứng minh cập nhật "Đã nhận" của tin anh
// gửi (sau 21:13:50) KHÔNG đi qua hai cửa trạng thái chuyên dụng —
// các móc chung nay ghi thêm mọi lần CHO QUA thuộc nhóm đã-xem (1) và
// đã-nhận (3), trần 400 dòng/phiên, tiền tố "dò đường 3 #…" (lần chặn
// đã có dòng ĐÃ CHẶN riêng). CHỈ ghi log — không đổi bất kỳ quyết
// định chặn/cho qua nào. Bài test: mở Zalo, gửi đúng 1 tin, ghi giờ
// PC nhảy "Đã nhận" → đối chiếu cửa nào động đậy quanh mốc đó.
// (2) Hết trùng icon (rà cơ học 1.4.2: 34 dòng chỉ có 29 icon): thêm
// 4 icon mới vẽ theo đúng phong cách neon của bộ 1.3.9 — 'log' (trang
// giấy) cho Xem nhật ký, 'warn' (tam giác cảnh báo) cho Báo cáo lỗi,
// 'info' (chữ i trong vòng tròn) cho dòng Trạng thái bản quyền,
// 'tabhide' (tab có mắt gạch chéo) cho hai công tắc Ẩn tab (cùng một
// chức năng ẩn tab nên dùng chung có chủ đích). Sau gán lại: 34 dòng
// / 33 icon, mỗi icon chỉ còn đúng 1 dòng trừ tabhide.
//
// 1.4.2 — LÀM CẢ HAI PHƯƠNG ÁN A + B cho vụ "Đã nhận" (anh chốt
// 2026-11-27, dựng trên bộ 1.4.1 mới nhất): cửa trạng thái Inbox 5 tham
// số (processUpdateStatus…withNewStatus:withUI:withDB:) từ nay KHÔNG
// CHẶN bất kỳ trạng thái nào nữa (A) — 1.3.4 chặn status==3 theo thang
// đã-xem mượn từ cửa seenTime, mà triệu chứng máy anh (tin mình gửi
// dừng ở "Đã gửi", không lên "Đã nhận") khớp với 3 ở cửa này là ĐÃ
// NHẬN. Tin mình gửi sẽ hiện đủ Đang gửi → Đã nhận → Đã xem; riêng tư
// phía tin đến do cửa mạng + cửa seenTime gánh như cũ. Đồng thời móc
// này thành tai mắt (B): ghi 40 lần gọi đầu + mọi lần status>=3 (trần
// 300/phiên) kèm threadId/msgType/UI/DB vào ZUS.log — vòng sau cần
// chặn lại thì có bằng chứng của CHÍNH cửa này. Đánh đổi đã nói rõ:
// người gửi tin đến có thể thấy "đã nhận" ngay khi tin tới máy mình —
// chờ bài test 2 chiều của anh phán quyết. Ngoài cửa này ra không
// đụng gì khác; 2 trang báo lỗi của 1.4.1 giữ nguyên.
//
// 1.4.1 — BÁO LỖI NHANH (anh chốt 2026-11-27, mẫu "Xem nhật ký" của
// DailyWallpaperPro): mục Trạng thái thêm 2 dòng — "Xem nhật ký" mở
// trang đọc ~300KB cuối của ZUS.log ngay trong Zalo, có nút Chia sẻ
// (gửi TRỌN file gốc), Làm mới và Xoá (hỏi lại trước; an toàn vì
// ZUSLog ghi nối tiếp từng dòng rồi đóng file ngay); "Báo cáo lỗi
// (.ips)" quét /var/mobile/Library/Logs/CrashReporter + /Library/Logs/
// CrashReporter tìm file Zalo*.ips mới nhất (tối đa 40), chạm là chia
// sẻ thẳng — mỗi lượt quét ghi kết quả vào log để biết thư mục có đọc
// được từ trong Zalo hay không. CHỈ thêm 2 trang xem/gửi, lõi chặn 45
// cửa + móc trạng thái Inbox giữ nguyên; vụ "Đã nhận" (A/B) vẫn để sau.
//
// 1.4.0 — HOÀN THIỆN GIAO DIỆN + ICON theo bộ xem trước anh duyệt
// (2026-11-27): đầu trang lớn cho 3 tab Riêng tư / Dữ liệu / Cá nhân hoá
// (icon tab 68pt phát sáng neon + tiêu đề lớn, Riêng tư có dòng phụ) qua
// tableHeaderView dựng bằng frame, dựng lại khi bề rộng bảng đổi; orb ở
// Tổng quan cắt lấy phần giữa của icon chính (chữ ZUS phủ đầy vòng tròn)
// + quầng sáng accent phía sau; glow icon dòng/thống kê/tab chọn tăng
// mạnh (bán kính 8–13, đậm 0.95). Tiêu đề dòng: giữ numberOfLines = 0 +
// chiều cao tự giãn (nay ghim thêm rowHeight/estimatedRowHeight cho
// chắc) — chữ KHÔNG bao giờ bị cắt "...", thiếu chỗ thì xuống dòng.
// Mục "Đoạn chat này" GIỮ BỐ CỤC BẢN CŨ theo ảnh anh gửi: các dòng phân
// đoạn không icon (bỏ icon phoneblock em thêm ở 1.3.9), chữ tối đa 2
// dòng. Lõi chặn 45 cửa + móc trạng thái Inbox GIỮ NGUYÊN — vụ "Đã
// nhận" (phương án A/B) anh chốt ĐỂ LÀM SAU, bản này không đụng.
//
// 1.3.4 — SỬA 3 LỖI ANH CHỐT NGÀY 2026-11-27:
// (1) "Đang gửi": cửa chung InboxDataManager.processUpdateStatus…withNewStatus:
//     (5 tham số) từ 1.0.6 bị chặn VÔ ĐIỀU KIỆN mỗi khi nhóm đã-xem bật — nuốt
//     luôn cập nhật trạng thái tin MÌNH GỬI ĐI (Đang gửi → Đã gửi/Đã nhận) dù tin
//     đã tới tay người nhận (đường gửi không có cửa nào). Nay móc RIÊNG đúng
//     kiểu như cửa seenTime: chỉ chặn khi newStatus == 3 (giá trị đã-xem — mọi
//     lần gọi của cửa seenTime trong log máy thật đều status=3, seenTime>0),
//     trạng thái khác cho qua nguyên vẹn; 40 lần gọi đầu ghi log đủ giá trị để
//     đối chiếu trên máy thật.
// (2) Ấn-giữ tab lệch xuống dưới: vùng nhận của tai nghe lớp ngoài tính theo
//     cửa sổ của chính view (không theo key window — lệch cửa sổ là rơi về dự
//     phòng), dải dự phòng tính đúng chiều cao thanh thật (49 + safe-area +
//     nới 12) thay cho 64pt cố định hụt mất phần trên của thanh; ghi log khung
//     thanh + 30 lần chạm thử đầu ở vùng đáy để đối chứng.
// (3) Lite cho máy yếu (model iPhone8–iPhone10 = 6s/7/8/X hoặc RAM ≤ 3,5 GB):
//     log gỡ lỗi mặc định TẮT (trừ khi người dùng đã tự đặt khoá debug), không
//     ghi log từng lần chặn, và CHỈ lắp các vòng dò quét class (xác nhận gọi /
//     ảnh gốc / emoji / dò cuộc gọi / dò undo / dò kho / quảng cáo / link) khi
//     tính năng tương ứng đang bật — bật giữa chừng thì lắp lúc đổi cài đặt.
//     Lõi 45 cửa giữ nguyên byte-identical.
//
// 1.3.9 — ĐẸP NHƯ DEMO + KHO THU HỒI CÓ TÊN: full bộ 37 icon neon nền
// trong suốt tạo riêng từng chiếc (khiên cho công tắc chính, đủ icon mọi
// dòng kể cả 2 tab cuối, chấm màu cho dòng bộ màu), kính blur THẬT sau
// thanh tab, icon phát sáng neon khi chọn/ở bộ Cinematic. Kho thu hồi:
// trích tên đoạn chat + tên người gửi + mã đoạn chat từ chính tin bị thu
// hồi (bản cũ lưu tên đoạn chat đang mở nên thẻ kho vô danh); thẻ hiện
// thêm dòng "trong <nhóm>" cho chat nhóm. Lõi chặn/fix cũ giữ nguyên.
//
// 1.3.8 — SỬA ĐÚNG THỦ PHẠM VĂNG KHI MỞ BẢNG: log 1.3.7 dừng ngay giữa
// viewDidLoad (sau dòng bản quyền của ZUSLoadPrefs, trước dòng bước 1/3)
// → lỗi nằm ở đoạn dựng view. Thủ phạm: vòng dựng 4 nút tab kích hoạt ràng
// buộc (activateConstraints) trỏ tới `bar` TRƯỚC khi nút được addSubview
// vào bar — hai view chưa chung hệ phân cấp, iOS ném NSGenericException
// "Unable to install constraint on view... outside the subtree". Sửa: gắn
// nút vào thanh trước, kích hoạt ràng buộc sau (mọi chỗ khác trong bản
// cinematic vốn đã đúng thứ tự này). Các lớp bắt lỗi + đánh dấu bước của
// 1.3.7 giữ lại làm bảo hiểm.
//
// 1.3.7 — BẮT LỖI VĂNG KHI MỞ BẢNG CỦA 1.3.6 (báo cáo + .ips của anh
// 2026-11-27 02:02): ấn-giữ tab mở bảng là Zalo văng (EXC_CRASH/SIGABRT,
// ngoại lệ không bắt trên luồng chính). File .ips bị Crashlytics của Zalo
// nuốt mất lý do ngoại lệ nên không đọc được dòng gây lỗi; đối chiếu log
// thì bảng 1.3.4 mở 4 lần/phiên bình thường → lỗi nằm ở code giao diện mới.
// Bản này bọc @try/@catch + ghi log từng bước quanh các đoạn mới (đuôi
// viewDidLoad, heightForRow, 3 ô hero/stats/journal, chuyển tab, thẻ kho):
// nếu ngoại lệ nằm trong các đoạn này, bảng KHÔNG văng nữa (ô lỗi rơi về ô
// thường) và ZUS.log ghi đích danh tên + lý do ngoại lệ để sửa dứt điểm.
//
// 1.3.6 — SỬA LỖI BUILD CỦA 1.3.5: bản 1.3.5 chết khi biên dịch vì em thêm
// TRÙNG cặp willDisplayHeader/FooterView (bảng ZUS vốn đã có sẵn một cặp từ
// trước). 1.3.6 chỉ xoá cặp trùng của em, giữ nguyên cặp gốc; còn lại giữ
// nguyên 1.3.5.
//
// 1.3.5 — GIAO DIỆN CINEMATIC + KHO THẺ KÍNH + SỬA XÁC NHẬN GỌI (anh chốt
// 2026-11-27). Toàn bộ fix của 1.3.4 giữ NGUYÊN VĂN (đã đối chiếu diff:
// whitelist 45 cửa, móc riêng cửa trạng thái Inbox, vùng ấn-giữ tab và
// Lite đều byte-identical). Ba việc mới:
// (1) Bảng ZUS dựng lại theo mẫu cinematic anh duyệt: nền tinh vân + orb
//     ZUS (asset nhúng base64 trong ZUSAssets.h, đúng tiền lệ ảnh nút mở
//     bảng), thanh tab DƯỚI đáy 4 tab Tổng quan / Riêng tư / Dữ liệu /
//     Cá nhân hoá, thẻ kính, icon neon từng dòng, khối thống kê 4 ô và
//     nhật ký theo đoạn chat có huy hiệu tổng. Mọi khoá/chức năng/handler
//     giữ nguyên — chỉ đổi cách bày. Cinematic chỉ ở bộ màu Tối (preset 0);
//     các bộ màu khác giữ nền phẳng như cũ.
// (2) Kho tin thu hồi thành thẻ kính: avatar chữ cái đầu + tên người gửi
//     (trích thêm ở ZUSVaultCapture, thiếu thì fallback tên đoạn chat) +
//     nội dung trích dẫn + giờ; chạm thẻ vẫn chép như cũ.
// (3) Xác nhận trước khi gọi: bỏ vòng quét xổ số (trần 4 móc theo thứ tự
//     class ngẫu nhiên — log 25/11: nhiều phiên 4 suất bị class hệ thống
//     ăn hết, cổng chưa từng kích hoạt). Nay móc THẲNG ZLCallManager /
//     ZACallOARouter / GroupCallPresentationInterface (kiểm chữ ký trước),
//     quét cũ chỉ còn dự phòng; mỗi móc ghi log 10 lần bắt được đầu tiên.
//
// SỬA GỐC VỤ VĂNG CỦA 1.0.4 (đã chứng minh ở mức lệnh máy từ file .ips và đúng
// file .deb đã cài): hàm thay thế chung ZUSGenericHook khai tham số kiểu `id`,
// dưới ARC trình biên dịch tự chèn objc_retain cho CẢ hai tham số ngay khi vào
// hàm. Hàm đích nào có tham số thứ hai là SỐ NGUYÊN (ví dụ phần `type:` của
// ConversationModel.updateLastSeenWithMessage:type:) thì lệnh retain đó đọc
// con số như một địa chỉ bộ nhớ → EXC_BAD_ACCESS tại đúng giá trị của con số
// (0x20), trên hàng đợi của model nhóm, chết trước khi kịp chặn hay ghi log.
// 1.0.5: mọi hàm thay thế khai tham số là __unsafe_unretained / void* — ARC
// không retain bất cứ tham số nào nữa; chữ ký gọi bản gốc cũng khai tương ứng.
//
// Cơ chế DANH SÁCH TRẮNG (từ 1.0.4): chỉ móc đúng các hàm GỬI trạng thái
// đã xem / đang nhập đã được kiểm chứng — từ log máy thật của bản 1.0.3 và từ bộ
// móc của ZaloTools (BVN) mà Quoc đã thử trên đúng bản Zalo này: lớp màn hình chat
// (BaseChatTVC), lớp xử lý (BaseChatProcessor), lớp quản lý hàng đợi + gửi
// (ChatSendSeenDataManager, ChatDataManager), lớp socket (ChatSocketCmdHelper)
// và lớp trạng thái trong máy (ConversationModel); 1.0.6 thêm lớp dữ liệu
// (ChatDataManager, ChatDataFlow, InboxDataManager, ChatProcessor). Tổng 36 hàm.
// 1.0.5 bỏ hai hàm sendGetChatSeen/sendGetGroupSeen từng có trong danh sách dự
// thảo: hai hàm đó LẤY danh sách người đã xem tin của CHÍNH mình — không thuộc
// luồng cần chặn, móc chúng có nguy cơ làm hỏng mục "ai đã xem" trong nhóm.
// Thêm ghi nhận "lần đầu được gọi" cho từng cửa: vòng thử sau chỉ cần nhìn log
// là biết cửa nào thật sự chạy khi mở đoạn chat, kể cả cửa được chuyển tiếp.
//
// 1.0.6 — HAI THAY ĐỔI TỪ LOG MÁY THẬT CỦA 1.0.5 (phiên 01:20 ngày 11-24):
// (a) 1.0.5 HẾT VĂNG THẬT nhưng chữ vẫn mất đậm, dù log chứng minh cả 25 cửa
// lắp được đều chạy và bị chặn khi mở nhóm — kể cả setLastSeenObject: trong
// máy và forceSendSeenServer ra máy chủ. Kết luận: luồng đánh dấu đã đọc còn
// chạy qua LỚP DỮ LIỆU (ghi trạng thái đã xem vào giao diện + cơ sở dữ liệu)
// nằm ngoài 25 cửa. 1.0.6 thêm 9 cửa lớp dữ liệu (tổng 36): họ
// processUpdateStatus...withUI:withDB: của ChatDataManager / ChatDataFlow /
// InboxDataManager, processResetUnread... của ChatProcessor, và
// updateMaxSeenGlobalId: / checkSendClearUnreadType: của ChatDataManager —
// tên hàm lấy từ danh sách ứng viên trong chính bản Zalo của máy (log 1.0.3).
// (b) ĐANG NHẬP: log 1.0.5 ghi rõ mã kiểu — sendTyping... trả về B,
// sendStatusTyping... trả về Q. Nguyên nhân bị từ chối ở 1.0.4 KHÔNG phải ký
// tự định tính (giả thuyết cũ đã sai): cổng chỉ nhận hàm trả về void. 1.0.6
// nới cổng cho mọi kiểu trả về vô hướng/con trỏ và mọi hàm thay thế trả lại
// long long: chuyển tiếp thì trả nguyên giá trị gốc, chặn thì trả 0.
//
// 1.1.0 — BẢN TÍNH NĂNG CHÍNH THỨC (anh duyệt ngày 2026-11-24, đổi tên ZUS).
// Nguyên tắc cứng: 36 cửa của 1.0.6 giữ nguyên; mọi thứ mới đều cộng thêm,
// tắt được từng món, hỏng thì chỉ hỏng phần mới.
// - Đổi thương hiệu ZU → ZUS (nút, bảng cài đặt, tên gói hiển thị); mã gói
//   com.anhdang.zalounseen và kho cài đặt giữ nguyên để không mất dữ liệu cũ.
// - Tách "đã nhận" thành nhóm riêng (nhóm 3, khoá hideDelivered, mặc định BẬT
//   = đúng hành vi 1.0.6): 5 cửa delivered của ChatSocketCmdHelper. Riêng lần
//   gọi nào mang cờ isSeen=YES thì vẫn chặn theo nhóm đã-xem dù đã-nhận đang
//   tắt — không để lọt đã-xem qua cửa hậu.
// - Chống thu hồi (nhóm 4, khoá antiRecall, mặc định BẬT): 7 cửa ở chuỗi xử
//   lý thu hồi (Zalo gọi là "undo"), điểm móc lấy từ chính dylib của
//   ZaloTools (BVN) vốn nhắm đúng thế hệ Zalo này: MSDataCoordinator
//   (handleRecallMessageNotification:, _handleRecallWithData:),
//   UndoChatProcessor.updateDBUndo... (hàm class), ChatUIManager
//   (processUndoWithSocketChatEntity:, handleUpdateUndo... — hàm class),
//   ChatEntity.preprocessMessageUndo, TalkTableItem.updateUndoWithParser:.
// - Ẩn "đã xem" cho Story (nhóm 1): StoryManager.updateSeenStoryStatus: +
//   StoryEntity.updateSeen: — tên hàm trong chính bản Zalo của máy (log 1.0.3).
// - Giữ màn hình sáng (khoá keepAwake, mặc định TẮT): không móc hàm nào —
//   chỉ đặt idleTimerDisabled lúc nạp và mỗi khi đổi cài đặt.
// - Cửa cài đặt ngay trong Zalo (khoá inAppUI, mặc định BẬT): nút tròn "ZUS"
//   trong màn hình chat (móc viewWillAppear: của BaseChatTVC, LUÔN chuyển
//   tiếp bản gốc trước, bọc try/catch) mở bảng công tắc ZUSSettingsController
//   viết riêng trong file này — ghi cùng kho prefs + cùng thông báo Darwin
//   nên đổi trong Zalo là ăn ngay; trang Cài đặt của máy vẫn giữ nguyên.
// - Vá vụ "tắt mà vẫn unseen" (từ log 2026-11-24): nạp lại kho cài đặt mỗi
//   khi mở đoạn chat + ghi log mỗi khi phát hiện cài đặt thay đổi.
// - Tải Story về máy (khoá storyDownload, mặc định TẮT): trả YES cho
//   isAllowDownloadCurrentStory trên lớp Story (điểm móc theo ZaloZen 3.0.0
//   vốn nhắm đúng thế hệ Zalo này) để Zalo tự hiện nút lưu của chính nó.
// - Màn chắn riêng tư (khoá privacyShield, mặc định TẮT): phủ mờ mọi cửa sổ
//   khi Zalo sắp rời tiền cảnh (ảnh chụp đa nhiệm không lộ nội dung), gỡ ra
//   ngay khi quay lại. Không móc hàm nào của Zalo.
// - Cảnh báo khi Zalo đổi phiên bản: ghi log + mốc chẩn đoán để đối chiếu
//   cửa móc sau mỗi lần Zalo cập nhật.
// - Backup/restore DANH BẠ (yêu cầu riêng của anh): xuất ZUS-Contacts.json /
//   .csv / .vcf vào Documents của Zalo; khôi phục = đối chiếu bản sao với
//   danh bạ hiện tại, liệt kê người đã mất, chạm để mở trang Zalo (có số)
//   hoặc chép mã Zalo. Nguồn bạn bè đi đường DÒ CÓ KIỂM SOÁT (xem
//   ZUSCollectFriends) vì chưa có bản đồ lớp bạn bè trong log cũ.
// - Hồ sơ ZUS: xuất/nhập toàn bộ công tắc ra file ZUS-Profile.json.
// ĐÃ LOẠI theo đúng quy tắc "chưa chắc thì khỏi" của anh: chỉnh riêng từng
// hội thoại, khoá đoạn chat bằng Face ID, ẩn trạng thái đang hoạt động (chưa
// có cửa), gửi ảnh gốc, tải media hàng loạt, gán nhãn bạn bè, ẩn avatar/tên/
// tin cuối + ẩn tab (nhóm giao diện — cần vòng dò riêng), chặn quảng cáo,
// chạm 2 lần sao chép, kho lưu tin nhắn, dịch trong chat, cảnh báo link lạ
// (cả bốn món sau cần đường đọc nội dung tin — vòng dò riêng), lên lịch gửi
// tin, ghi âm cuộc gọi, phát nền khi tắt màn hình (anh tự bỏ).
//
// Vì sao bỏ cơ chế dò theo mẫu của 1.0.0–1.0.3: log 1.0.3 cho thấy mẫu khớp theo
// chuỗi con đã nổ tung — chữ "read" nằm trong "thread", "already", "ready", "reader"
// nên 1.162 ứng viên lọt lưới, 877 hàm bị móc, phần lớn là hàm gán dữ liệu
// (setThreadId:...) khắp app. Chặn các hàm gán đó làm Zalo sập ngay khi mở.
// Từ 1.0.4: không quét, không khớp mẫu — danh sách cố định, hàm nào không thấy
// hoặc kiểu dữ liệu không khớp kỳ vọng thì ghi log và bỏ qua, tuyệt đối không
// đụng vào phần còn lại của app.

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <substrate.h>
#import <LocalAuthentication/LocalAuthentication.h>
#import <Photos/Photos.h>
#import <Security/Security.h>
#import <CommonCrypto/CommonDigest.h>
#import <sqlite3.h>
#import <sys/utsname.h>
#import "ZUSShared.h"
#import "ZUSAssets.h"
#import "ZUSModBridge.h"

// ---------------- Cài đặt ----------------
static BOOL gEnabled = YES;
static BOOL gUnseen = YES;
static BOOL gHideTyping = YES;
static BOOL gDebug = YES;
static BOOL gHideDelivered = YES; // 1.1.0: mặc định BẬT = đúng hành vi 1.0.6
static BOOL gAntiRecall = YES;
static BOOL gKeepAwake = NO;
static BOOL gInAppUI = YES;
static BOOL gLongPressTab = YES; // 1.1.1: ấn giữ thanh tab mở bảng ZUS
static BOOL gStoryDownload = NO;
static BOOL gPrivacyShield = NO;
static BOOL gPrefsSeen = NO;
// 1.3.4: chế độ Lite cho máy yếu + bộ đếm log chạm thử vùng thanh tab.
// Khai báo ở đây (trước mọi hàm dùng) — bài học thứ tự khai báo AGENTS #29.
static BOOL gLiteMode = NO;
static BOOL gLiteChecked = NO;
static int gZUSTabTouchLogCount = 0;

static void ZUSLog(NSString *fmt, ...);

// ----- Kho prefs CHUNG (1.1.2) -----
// Bài học đắt của 1.1.1: CFPreferences gọi từ trong Zalo rơi vào kho
// container của Zalo, còn trang Cài đặt ghi vào file chung
// /var/mobile/Library/Preferences — hai kho lệch nhau khiến anh tắt tổng
// trong Zalo rồi gạt lại ở Cài đặt suốt một giờ mà tweak không hề biết.
// Từ 1.1.2: FILE CHUNG là nguồn chính — đọc file trước (không có khoá mới
// ngã về CFPreferences rồi mặc định), ghi thì ghi CẢ HAI nơi cho hai kho
// hội tụ dần. Kết quả đọc/ghi file đều có log để kiểm chứng trên máy thật.
static NSString *ZUSSharedPrefsPath(void) {
    // 1.1.3: tiến trình nằm trong container của Zalo thì file domain nằm
    // ngay trong container đó — đọc/ghi trực tiếp được, không qua cfprefsd
    // (1.1.2 đã chứng minh đường /var/mobile bị sandbox chặn cả hai chiều).
    // Ngoài container thì giữ đường toàn cục.
    NSString *home = NSHomeDirectory();
    if ([home containsString:@"/Containers/"]) {
        return [[[home stringByAppendingPathComponent:@"Library/Preferences"]
                 stringByAppendingPathComponent:ZUS_DOMAIN] stringByAppendingString:@".plist"];
    }
    return [@"/var/mobile/Library/Preferences/" stringByAppendingString:[ZUS_DOMAIN stringByAppendingString:@".plist"]];
}
static NSDictionary *ZUSReadFilePrefs(void) {
    return [NSDictionary dictionaryWithContentsOfFile:ZUSSharedPrefsPath()];
}
static BOOL gFileWriteLogged = NO;
// Mọi lần sửa file chung đều qua một khoá duy nhất (đọc–sửa–ghi là một khối)
// để luồng chặn tin và luồng giao diện không ghi đè lẫn nhau.
static NSObject *ZUSPrefsFileLock(void) {
    static NSObject *lock = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ lock = [[NSObject alloc] init]; });
    return lock;
}
static void ZUSWriteSharedValue(NSString *key, id value) {
    NSMutableDictionary *fp = nil;
    BOOL wok = NO;
    @synchronized (ZUSPrefsFileLock()) {
        fp = [ZUSReadFilePrefs() mutableCopy];
        if (!fp) fp = [NSMutableDictionary dictionary];
        if (value) fp[key] = value; else [fp removeObjectForKey:key];
        wok = [fp writeToFile:ZUSSharedPrefsPath() atomically:YES];
    }
    if (!gFileWriteLogged) {
        gFileWriteLogged = YES;
        ZUSLog(@"ghi file prefs chung: %@", wok ? @"OK" : @"THẤT BẠI (có thể bị sandbox chặn ghi — đọc log nguồn cài đặt để đối chiếu)");
    }
    CFPreferencesSetAppValue((__bridge CFStringRef)key, (__bridge CFPropertyListRef)value, (__bridge CFStringRef)ZUS_DOMAIN);
    CFPreferencesAppSynchronize((__bridge CFStringRef)ZUS_DOMAIN);
}

static BOOL ZUSReadBool(NSString *key, BOOL def) {
    id fv = ZUSReadFilePrefs()[key];
    if ([fv isKindOfClass:[NSNumber class]]) return [fv boolValue];
    CFPropertyListRef v = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)ZUS_DOMAIN);
    if (!v) return def;
    BOOL r = def;
    if (CFGetTypeID(v) == CFBooleanGetTypeID()) r = CFBooleanGetValue((CFBooleanRef)v);
    else if (CFGetTypeID(v) == CFNumberGetTypeID()) { int n = 0; CFNumberGetValue((CFNumberRef)v, kCFNumberIntType, &n); r = (n != 0); }
    CFRelease(v);
    return r;
}

// ----- 1.1.5: lịch giờ / cài riêng theo đoạn chat / khoá / nhật ký -----
static BOOL gSchedEnabled = NO;
static int gSchedFrom = 22 * 60;
static int gSchedTo = 7 * 60;
static BOOL gLinkWarning = NO;
static BOOL gAdBlock = NO;
// 1.3.0: cờ tính năng vòng 1.3.0 (mặc định TẮT hết — anh chủ động bật).
static BOOL gHideTabDiscover = NO;
static BOOL gHideTabTimeline = NO;
static BOOL gConfirmCall = NO;
static BOOL gPhotoOriginal = NO;
static BOOL gMoreEmoji = NO;
// 1.4.26: cờ các khối gộp từ ZolaRK (mặc định TẮT hết — anh
// chủ động bật từng cái trong bảng ZUS, mục Mở rộng).
static BOOL gRewriteRecall = NO;
static BOOL gVoicePack = NO;
static BOOL gAnonEdit = NO;
static BOOL gAIReply = NO;
// 1.4.29: cờ 3 tính năng mới — khoá gửi nhầm / làm mờ /
// gửi đếm ngược (mặc định TẮT hết; đếm ngược mặc định 10
// giây) + sổ uid làm mờ nạp sẵn vào RAM cho móc hiển thị.
static BOOL gSendLock = NO;
static BOOL gBlurPrivate = NO;
static BOOL gSendCountdown = NO;
static int gCDSeconds = 10;
static NSSet *gBlurUidSet = nil;
// 1.4.31: công tắc tự kiểm tra cập nhật Zalo (mặc định BẬT
// theo spec anh đã chốt) — nạp trong ZUSLoadPrefs.
static BOOL gUpdCheck = YES;
static NSDictionary *gCallBlock = nil; // threadId -> 0 tắt / 1 im lặng / 2 máy bận
static BOOL gLicensed = NO;
static int gLicenseState = 0;
static NSString *gLicenseName = @"";
static int gLicenseDaysLeft = -1;
static void ZUSShowActivationPopup(void);
static void ZUSDismissActivationPopup(void);
static NSString *ZUSDeviceCode(void);
static NSString *ZUSReadString(NSString *key);
static void ZUSApplyTabHiding(void);
// 1.3.4: khai báo trước cho nhánh Lite trong ZUSPrefsChanged (định nghĩa ở
// phần tính năng phía dưới) — thiếu là chết "undeclared function" (AGENTS #29).
static void ZUSInstallCallBlock(void);
static void ZUSInstallConfirmCall(void);
static void ZUSInstallTabHideHook(void);
static void ZUSInstallPhotoOriginal(void);
static void ZUSInstallEmojiProbe(void);
static void ZUSInstallAdDiscovery(void);
static void ZUSInstallLinkHooks(void);
static UIViewController *ZUSTopVC(void);
static NSDictionary *gPerChat = nil;
static NSDictionary *gLockedChats = nil;
static NSMutableDictionary *gJournal = nil;
static NSString *gZUSCurrentThreadID = nil;
static NSString *gZUSCurrentThreadName = nil;
static BOOL ZUSScheduleActiveNow(void);
static NSString *ZUSCatKey(int cat);

static id ZUSReadObject(NSString *key) {
    id fv = ZUSReadFilePrefs()[key];
    if (fv) return fv;
    CFPropertyListRef v = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)ZUS_DOMAIN);
    return (__bridge_transfer id)v;
}

static int ZUSReadInt(NSString *key, int def) {
    id v = ZUSReadObject(key);
    return [v isKindOfClass:[NSNumber class]] ? [v intValue] : def;
}

// ----- 1.3.4: nhận diện máy yếu cho chế độ Lite -----
// Yếu = model iPhone8.x–iPhone10.x (6s/6s Plus/7/7 Plus/8/8 Plus/X, chip
// A9–A11) hoặc RAM ≤ 3,5 GB (bắt thêm các máy 2–3 GB như XR). Chỉ tính một
// lần mỗi phiên; kết quả ghi log một dòng để đối chiếu trên máy thật.
static BOOL ZUSDetectLiteMode(void) {
    if (gLiteChecked) return gLiteMode;
    gLiteChecked = YES;
    BOOL weak = NO;
    NSString *machine = @"?";
    struct utsname u;
    if (uname(&u) == 0) {
        machine = [NSString stringWithUTF8String:u.machine] ?: @"?";
        if ([machine hasPrefix:@"iPhone"]) {
            int major = [[machine substringFromIndex:6] intValue];
            if (major >= 8 && major <= 10) weak = YES;
        }
    }
    unsigned long long ram = [NSProcessInfo processInfo].physicalMemory;
    if (ram > 0 && ram <= 3758096384ULL) weak = YES;
    gLiteMode = weak;
    ZUSLog(@"Lite: %@ (model %@, RAM %.1f GB)", weak ? @"BẬT — máy yếu" : @"tắt — máy đủ mạnh", machine, (double)ram / 1073741824.0);
    return weak;
}


// ---------------- Bản quyền — key kích hoạt (1.2.0 thử nghiệm dùng thử, 1.2.1 bản dùng thật) ----------------
// Key có chữ ký ECDSA P-256; tweak chỉ giữ khoá CÔNG KHAI để kiểm tra,
// khoá bí mật nằm ở công cụ sinh key riêng (không có trong gói này).
static NSData *ZUSBase32Decode(NSString *str) {
    static int table[256];
    static BOOL built = NO;
    if (!built) {
        for (int i = 0; i < 256; i++) table[i] = -1;
        const char *alpha = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";
        for (int i = 0; i < 32; i++) table[(unsigned char)alpha[i]] = i;
        built = YES;
    }
    NSMutableData *out = [NSMutableData data];
    int buffer = 0, bits = 0;
    for (NSUInteger i = 0; i < str.length; i++) {
        unichar c = [str characterAtIndex:i];
        if (c > 255) continue;
        int v = table[c];
        if (v < 0) continue;
        buffer = (buffer << 5) | v;
        bits += 5;
        if (bits >= 8) {
            int byte = (buffer >> (bits - 8)) & 0xFF;
            [out appendBytes:&byte length:1];
            bits -= 8;
            buffer &= (bits > 0) ? ((1 << bits) - 1) : 0;
        }
    }
    return out;
}


// SecKeyVerifySignature voi thuat toan ...X962... doi chu ky o dinh
// dang X9.62 = DER (SEQUENCE cua 2 INTEGER), KHONG phai raw r||s.
// Key cua ZUS luu chu ky raw 64 byte nen phai chuyen truoc khi kiem.
static NSData *ZUSRawSigToDER(NSData *sig) {
    if (sig.length != 64) return nil;
    const unsigned char *b = sig.bytes;
    int rOff = 0;
    while (rOff < 31 && b[rOff] == 0) rOff++;
    int sOff = 0;
    while (sOff < 31 && b[32 + sOff] == 0) sOff++;
    int rLen = 32 - rOff, sLen = 32 - sOff;
    BOOL rPad = (b[rOff] & 0x80) != 0;
    BOOL sPad = (b[32 + sOff] & 0x80) != 0;
    int rIntLen = rLen + (rPad ? 1 : 0);
    int sIntLen = sLen + (sPad ? 1 : 0);
    int total = 2 + rIntLen + 2 + sIntLen;
    NSMutableData *der = [NSMutableData data];
    unsigned char hdr[2] = {0x30, (unsigned char)total};
    [der appendBytes:hdr length:2];
    unsigned char ih[2] = {0x02, (unsigned char)rIntLen};
    [der appendBytes:ih length:2];
    if (rPad) { unsigned char z = 0; [der appendBytes:&z length:1]; }
    [der appendBytes:b + rOff length:(NSUInteger)rLen];
    ih[1] = (unsigned char)sIntLen;
    [der appendBytes:ih length:2];
    if (sPad) { unsigned char z = 0; [der appendBytes:&z length:1]; }
    [der appendBytes:b + 32 + sOff length:(NSUInteger)sLen];
    return der;
}

static NSDictionary *ZUSVerifyLicenseKey(NSString *keyStr) {
    if (!keyStr) return nil;
    NSString *clean = [[[keyStr uppercaseString] stringByReplacingOccurrencesOfString:@"-" withString:@""] stringByReplacingOccurrencesOfString:@" " withString:@""];
    clean = [clean stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (![clean hasPrefix:@"ZUS1"]) return nil;
    NSData *blob = ZUSBase32Decode([clean substringFromIndex:4]);
    if (blob.length < 15 + 64) return nil;
    NSData *payload = [blob subdataWithRange:NSMakeRange(0, blob.length - 64)];
    NSData *sig = [blob subdataWithRange:NSMakeRange(blob.length - 64, 64)];
    NSData *pubData = [[NSData alloc] initWithBase64EncodedString:@"BGf4pk7m5Mn5Kr90UUd4jCLJT4U7+D3V1pa5+/5FM+6azD5oExYTyoHGnN/0ufW70BTDRttd3ri11KvujCYYFj4=" options:0];
    NSDictionary *attrs = @{(__bridge id)kSecAttrKeyType: (__bridge id)kSecAttrKeyTypeECSECPrimeRandom,
                            (__bridge id)kSecAttrKeyClass: (__bridge id)kSecAttrKeyClassPublic,
                            (__bridge id)kSecAttrKeySizeInBits: @256};
    SecKeyRef pub = SecKeyCreateWithData((__bridge CFDataRef)pubData, (__bridge CFDictionaryRef)attrs, NULL);
    if (!pub) { ZUSLog(@"bản quyền: tạo khoá công khai thất bại"); return nil; }
    NSData *sigDER = ZUSRawSigToDER(sig);
    BOOL ok = sigDER && SecKeyVerifySignature(pub, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, (__bridge CFDataRef)payload, (__bridge CFDataRef)sigDER, NULL);
    CFRelease(pub);
    if (!ok) { ZUSLog(@"bản quyền: chữ ký key KHÔNG khớp"); return nil; }
    const unsigned char *b = payload.bytes;
    int ver = b[0], kind = b[1];
    if (ver != 1 || kind == 2) return nil;
    unsigned field = ((unsigned)b[2] << 24) | ((unsigned)b[3] << 16) | ((unsigned)b[4] << 8) | b[5];
    int nameLen = b[14];
    NSString *name = @"";
    if ((int)payload.length >= 15 + nameLen && nameLen > 0)
        name = [[NSString alloc] initWithBytes:b + 15 length:(NSUInteger)nameLen encoding:NSUTF8StringEncoding] ?: @"";
    return @{@"kind": @(kind), @"exp": @(field), @"devHash": [payload subdataWithRange:NSMakeRange(6, 8)], @"name": name};
}

static NSString *ZUSKeychainGet(NSString *account) {
    NSDictionary *q = @{(__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
                        (__bridge id)kSecAttrService: @"com.anhdang.zus.state",
                        (__bridge id)kSecAttrAccount: account,
                        (__bridge id)kSecReturnData: @YES,
                        (__bridge id)kSecMatchLimit: (__bridge id)kSecMatchLimitOne};
    CFTypeRef out = NULL;
    if (SecItemCopyMatching((__bridge CFDictionaryRef)q, &out) == errSecSuccess && out) {
        NSData *d = (__bridge_transfer NSData *)out;
        return [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding];
    }
    return nil;
}

static void ZUSKeychainSet(NSString *account, NSString *value) {
    NSData *d = [value dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *idq = @{(__bridge id)kSecClass: (__bridge id)kSecClassGenericPassword,
                          (__bridge id)kSecAttrService: @"com.anhdang.zus.state",
                          (__bridge id)kSecAttrAccount: account};
    OSStatus st = SecItemUpdate((__bridge CFDictionaryRef)idq, (__bridge CFDictionaryRef)@{(__bridge id)kSecValueData: d});
    if (st == errSecItemNotFound) {
        NSMutableDictionary *add = [idq mutableCopy];
        add[(__bridge id)kSecValueData] = d;
        add[(__bridge id)kSecAttrAccessible] = (__bridge id)kSecAttrAccessibleAfterFirstUnlock;
        SecItemAdd((__bridge CFDictionaryRef)add, NULL);
    }
}

static NSString *ZUSDeviceCode(void) {
    NSString *uuid = ZUSKeychainGet(@"dev");
    if (!uuid.length) {
        uuid = NSUUID.UUID.UUIDString;
        ZUSKeychainSet(@"dev", uuid);
    }
    unsigned char dig[CC_SHA256_DIGEST_LENGTH];
    const char *u = [uuid UTF8String];
    CC_SHA256(u, (CC_LONG)strlen(u), dig);
    NSMutableString *hex = [NSMutableString string];
    for (int i = 0; i < 6; i++) [hex appendFormat:@"%02X", dig[i]];
    return [NSString stringWithFormat:@"%@-%@-%@", [hex substringWithRange:NSMakeRange(0, 4)], [hex substringWithRange:NSMakeRange(4, 4)], [hex substringWithRange:NSMakeRange(8, 4)]];
}

static NSData *ZUSDeviceHash(void) {
    NSString *code = [ZUSDeviceCode() stringByReplacingOccurrencesOfString:@"-" withString:@""];
    unsigned char dig[CC_SHA256_DIGEST_LENGTH];
    const char *u = [code UTF8String];
    CC_SHA256(u, (CC_LONG)strlen(u), dig);
    return [NSData dataWithBytes:dig length:8];
}

static NSString *ZUSKeyHashHex(NSString *key) {
    const char *u = [key UTF8String];
    unsigned char dig[CC_SHA256_DIGEST_LENGTH];
    CC_SHA256(u, (CC_LONG)strlen(u), dig);
    NSMutableString *h = [NSMutableString string];
    for (int i = 0; i < 8; i++) [h appendFormat:@"%02x", dig[i]];
    return h;
}

// Đánh giá trạng thái bản quyền — BẢN DÙNG THẬT (anh chốt ở 1.2.1):
// KHÔNG có dùng thử. Chỉ key hợp lệ mới mở được chức năng. Kết quả
// được ghi đệm vào file chung để trang Cài đặt đọc và tự khoá theo.
static void ZUSLicenseEvaluate(void) {
    gLicenseState = 0;
    gLicensed = NO;
    gLicenseName = @"";
    gLicenseDaysLeft = -1;
    NSString *key = ZUSReadString(ZUS_KEY_LICENSE);
    NSDictionary *info = key.length ? ZUSVerifyLicenseKey(key) : nil;
    if (info) {
        int kind = [info[@"kind"] intValue];
        long long field = [info[@"exp"] longLongValue];
        long long nowDay = (long long)([[NSDate date] timeIntervalSince1970] / 86400.0);
        BOOL ok = NO;
        if (kind == 1) {
            ok = YES;
        } else if (kind == 0) {
            if ([info[@"devHash"] isEqualToData:ZUSDeviceHash()] && (field == 0 || nowDay <= field)) {
                ok = YES;
                if (field) gLicenseDaysLeft = (int)(field - nowDay);
            }
        } else if (kind == 3) {
            NSString *kh = ZUSKeyHashHex(key);
            long long actDay = 0;
            id rec = ZUSReadObject(@"licenseAct");
            if ([rec isKindOfClass:[NSDictionary class]] && [rec[@"hash"] isEqualToString:kh]) actDay = [rec[@"day"] longLongValue];
            NSString *ka = ZUSKeychainGet(@"ta");
            if (ka) {
                NSArray *parts = [ka componentsSeparatedByString:@":"];
                if (parts.count == 2 && [parts[0] isEqualToString:kh]) actDay = MAX(actDay, [parts[1] longLongValue]);
            }
            if (actDay <= 0) {
                actDay = nowDay;
                ZUSWriteSharedValue(@"licenseAct", @{@"hash": kh, @"day": @(actDay)});
                ZUSKeychainSet(@"ta", [NSString stringWithFormat:@"%@:%lld", kh, actDay]);
            }
            if (nowDay < actDay + field) { ok = YES; gLicenseDaysLeft = (int)(actDay + field - nowDay); }
        }
        if (ok) { gLicensed = YES; gLicenseState = 1; gLicenseName = info[@"name"] ?: @""; }
    }
    static int sLastWritten = -1;
    if (gLicenseState != sLastWritten) {
        sLastWritten = gLicenseState;
        ZUSWriteSharedValue(@"licenseState", @(gLicenseState));
        ZUSWriteSharedValue(@"licenseName", gLicenseName);
    }
    ZUSLog(@"bản quyền: %@ (key còn %d ngày)", gLicensed ? @"ĐÃ KÍCH HOẠT" : @"CHƯA KÍCH HOẠT", gLicenseDaysLeft);
}

static BOOL ZUSActivateWithKey(NSString *keyStr) {
    NSString *k = [keyStr stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSDictionary *info = ZUSVerifyLicenseKey(k);
    if (!info) return NO;
    if ([info[@"kind"] intValue] == 0 && ![info[@"devHash"] isEqualToData:ZUSDeviceHash()]) return NO;
    ZUSWriteSharedValue(ZUS_KEY_LICENSE, k);
    ZUSLicenseEvaluate();
    return gLicensed;
}

static NSString *ZUSLicenseStatusText(void) {
    if (gLicenseState == 1) {
        if (gLicenseDaysLeft < 0) return [NSString stringWithFormat:@"Đã kích hoạt — %@ (vĩnh viễn)", gLicenseName];
        return [NSString stringWithFormat:@"Đã kích hoạt — %@ (còn %d ngày)", gLicenseName, gLicenseDaysLeft];
    }
    return @"Chưa kích hoạt — nhập key để sử dụng";
}

static void ZUSLoadPrefs(void) {
    BOOL oEnabled = gEnabled, oUnseen = gUnseen, oTyping = gHideTyping, oDeliv = gHideDelivered, oRecall = gAntiRecall;
    CFPreferencesAppSynchronize((__bridge CFStringRef)ZUS_DOMAIN);
    gEnabled = ZUSReadBool(ZUS_KEY_ENABLED, YES);
    gUnseen = ZUSReadBool(ZUS_KEY_UNSEEN, YES);
    gHideTyping = ZUSReadBool(ZUS_KEY_TYPING, YES);
    gDebug = ZUSReadBool(ZUS_KEY_DEBUG, YES);
    // 1.3.4 Lite: máy yếu thì log gỡ lỗi mặc định TẮT — mỗi dòng log là một
    // lần mở/ghi/đóng file, trên máy yếu + flash cũ là nguồn lag thật. Chỉ
    // tắt khi người dùng CHƯA từng tự đặt khoá debug (cả file chung lẫn
    // CFPreferences); đã đặt rõ ràng thì tôn trọng giá trị đó.
    if (ZUSDetectLiteMode()) {
        BOOL dbgExplicit = [ZUSReadFilePrefs()[ZUS_KEY_DEBUG] isKindOfClass:[NSNumber class]];
        if (!dbgExplicit) {
            CFPropertyListRef dv = CFPreferencesCopyAppValue((__bridge CFStringRef)ZUS_KEY_DEBUG, (__bridge CFStringRef)ZUS_DOMAIN);
            if (dv) { dbgExplicit = YES; CFRelease(dv); }
        }
        if (!dbgExplicit) gDebug = NO;
    }
    gHideDelivered = ZUSReadBool(ZUS_KEY_DELIVERED, YES);
    gAntiRecall = ZUSReadBool(ZUS_KEY_ANTIRECALL, YES);
    gKeepAwake = ZUSReadBool(ZUS_KEY_AWAKE, NO);
    gInAppUI = ZUSReadBool(ZUS_KEY_INAPP, YES);
    gLongPressTab = ZUSReadBool(ZUS_KEY_LONGTAB, YES);
    gStoryDownload = ZUSReadBool(ZUS_KEY_STORYDL, NO);
    gPrivacyShield = ZUSReadBool(ZUS_KEY_SHIELD, NO);
    if (gPrefsSeen && (oEnabled != gEnabled || oUnseen != gUnseen || oTyping != gHideTyping || oDeliv != gHideDelivered || oRecall != gAntiRecall))
        ZUSLog(@"cài đặt đổi: bật=%d đã-xem=%d đã-nhận=%d đang-nhập=%d thu-hồi=%d", gEnabled, gUnseen, gHideDelivered, gHideTyping, gAntiRecall);
    gSchedEnabled = ZUSReadBool(ZUS_KEY_SCHED, NO);
    gSchedFrom = ZUSReadInt(ZUS_KEY_SCHEDFROM, 22 * 60);
    gSchedTo = ZUSReadInt(ZUS_KEY_SCHEDTO, 7 * 60);
    gLinkWarning = ZUSReadBool(ZUS_KEY_LINKWARN, NO);
    gAdBlock = ZUSReadBool(ZUS_KEY_ADBLOCK, NO);
    gHideTabDiscover = ZUSReadBool(ZUS_KEY_HIDETABDISC, NO);
    gHideTabTimeline = ZUSReadBool(ZUS_KEY_HIDETABTIME, NO);
    gConfirmCall = ZUSReadBool(ZUS_KEY_CONFIRMCALL, NO);
    gPhotoOriginal = ZUSReadBool(ZUS_KEY_PHOTOORIG, NO);
    gMoreEmoji = ZUSReadBool(ZUS_KEY_MOREEMOJI, NO);
    gRewriteRecall = ZUSReadBool(ZUS_KEY_REWRITE, NO);
    gVoicePack = ZUSReadBool(ZUS_KEY_VOICEPACK, NO);
    gAnonEdit = ZUSReadBool(ZUS_KEY_ANON, NO);
    gAIReply = ZUSReadBool(ZUS_KEY_AIREPLY, NO);
    gSendLock = ZUSReadBool(ZUS_KEY_SENDLOCK, NO);
    gBlurPrivate = ZUSReadBool(ZUS_KEY_BLUR, NO);
    gSendCountdown = ZUSReadBool(ZUS_KEY_COUNTDOWN, NO);
    gCDSeconds = ZUSReadInt(ZUS_KEY_CDSECONDS, 10);
    gUpdCheck = ZUSReadBool(ZUS_KEY_UPDCHECK, YES);
    { id bu = ZUSReadObject(ZUS_KEY_BLURUIDS); gBlurUidSet = [bu isKindOfClass:[NSArray class]] ? [NSSet setWithArray:bu] : [NSSet set]; }
    { id cb = ZUSReadObject(ZUS_KEY_CALLBLOCK); gCallBlock = [cb isKindOfClass:[NSDictionary class]] ? cb : @{}; }
    ZUSLicenseEvaluate();
    { id pc = ZUSReadObject(ZUS_KEY_PERCHAT); gPerChat = [pc isKindOfClass:[NSDictionary class]] ? pc : @{}; }
    { id lc = ZUSReadObject(ZUS_KEY_LOCKED); gLockedChats = [lc isKindOfClass:[NSDictionary class]] ? lc : @{}; }
    { id j = ZUSReadObject(ZUS_KEY_JOURNAL); gJournal = [j isKindOfClass:[NSDictionary class]] ? [j mutableCopy] : [NSMutableDictionary dictionary]; }
    gPrefsSeen = YES;
}

// Giữ màn hình sáng: không móc hàm nào của Zalo — chỉ đặt cờ của hệ thống
// trên luồng chính, lúc nạp và mỗi khi cài đặt thay đổi.
static void ZUSApplyAwake(void) {
    BOOL want = gEnabled && gKeepAwake;
    dispatch_async(dispatch_get_main_queue(), ^{
        [UIApplication sharedApplication].idleTimerDisabled = want;
    });
}

static void ZUSPrefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    ZUSLoadPrefs();
    ZUSApplyAwake();
    ZUSApplyTabHiding();
    // 1.3.4 Lite: lúc khởi động đã bỏ qua các vòng dò của tính năng đang tắt;
    // người dùng bật tính năng nào giữa chừng thì lắp móc của nó ngay lúc này
    // (mọi hàm lắp đều tự chống lắp trùng), khỏi bắt mở lại Zalo.
    if (gLiteMode) {
        if (gCallBlock.count) ZUSInstallCallBlock();
        if (gConfirmCall) ZUSInstallConfirmCall();
        if (gPhotoOriginal) ZUSInstallPhotoOriginal();
        if (gMoreEmoji) ZUSInstallEmojiProbe();
        if (gAdBlock) ZUSInstallAdDiscovery();
        if (gLinkWarning) ZUSInstallLinkHooks();
    }
}

// Ghi một khoá cài đặt rồi phát thông báo để chính tweak nạp lại ngay (dùng
// cho bảng công tắc trong Zalo; trang Cài đặt của máy đi đường Preferences).
static void ZUSSetPrefBool(NSString *key, BOOL val) {
    ZUSWriteSharedValue(key, @(val));
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
}

// ---------------- Log ----------------
static NSString *gLogPath = nil;
static id gLogLock = nil;
static NSDateFormatter *gLogFmt = nil;

static void ZUSLog(NSString *fmt, ...) {
    if (!gDebug) return;
    va_list ap; va_start(ap, fmt);
    NSString *msg = [[NSString alloc] initWithFormat:fmt arguments:ap];
    va_end(ap);
    NSLog(@"[ZUS] %@", msg);
    if (!gLogPath || !gLogLock) return;
    NSString *line = [NSString stringWithFormat:@"%@ %@\n", [gLogFmt stringFromDate:[NSDate date]], msg];
    @synchronized (gLogLock) {
        NSFileHandle *h = [NSFileHandle fileHandleForWritingAtPath:gLogPath];
        if (h) { [h seekToEndOfFile]; [h writeData:[line dataUsingEncoding:NSUTF8StringEncoding]]; [h closeFile]; }
        else [line writeToFile:gLogPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    }
}

// ---------------- 1.4.26: cầu nối cho các module gộp ----------------
// Các file ZUSVoice.m / ZUSAnon.m / ZUSAIR.m chỉ nhìn thấy
// Tweak.x qua ZUSModBridge.h: đọc công tắc từ biến RAM đã nạp
// (O(1), an toàn ở đường nóng), ghi log qua đúng đường ZUSLog,
// đọc/ghi prefs qua kho chung của ZUS.
BOOL ZUSModEnabled(ZUSModFeature feature) {
    switch (feature) {
        case ZUSModFeatureRewrite: return gRewriteRecall;
        case ZUSModFeatureVoice:   return gVoicePack;
        case ZUSModFeatureAnon:    return gAnonEdit;
        case ZUSModFeatureAI:      return gAIReply;
    }
    return NO;
}

void ZUSModLog(NSString *format, ...) {
    va_list ap; va_start(ap, format);
    NSString *msg = [[NSString alloc] initWithFormat:format arguments:ap];
    va_end(ap);
    ZUSLog(@"%@", msg);
}

id _Nullable ZUSModPref(NSString *key) {
    return ZUSReadObject(key);
}

void ZUSModSetPref(NSString *key, id _Nullable value) {
    ZUSWriteSharedValue(key, value);
}

// ---------------- Chẩn đoán (ghi vào kho cài đặt cho trang Cài đặt đọc) ----------------
static long gBlockedRead = 0;
static long gBlockedTyping = 0;
static long gBlockedDelivered = 0;
static long gBlockedRecall = 0;
static NSString *gLastEvent = @"";
static NSTimeInterval gLastDiagWrite = 0;

static void ZUSWriteDiag(void) {
    CFPreferencesSetAppValue((__bridge CFStringRef)ZUS_DIAG_BLOCKED_READ, (__bridge CFPropertyListRef)@(gBlockedRead), (__bridge CFStringRef)ZUS_DOMAIN);
    CFPreferencesSetAppValue((__bridge CFStringRef)ZUS_DIAG_BLOCKED_TYPE, (__bridge CFPropertyListRef)@(gBlockedTyping), (__bridge CFStringRef)ZUS_DOMAIN);
    CFPreferencesSetAppValue((__bridge CFStringRef)ZUS_DIAG_BLOCKED_DELIV, (__bridge CFPropertyListRef)@(gBlockedDelivered), (__bridge CFStringRef)ZUS_DOMAIN);
    CFPreferencesSetAppValue((__bridge CFStringRef)ZUS_DIAG_BLOCKED_RECALL, (__bridge CFPropertyListRef)@(gBlockedRecall), (__bridge CFStringRef)ZUS_DOMAIN);
    CFPreferencesSetAppValue((__bridge CFStringRef)ZUS_DIAG_LAST, (__bridge CFPropertyListRef)gLastEvent, (__bridge CFStringRef)ZUS_DOMAIN);
    CFPreferencesAppSynchronize((__bridge CFStringRef)ZUS_DOMAIN);
    gLastDiagWrite = [NSDate timeIntervalSinceReferenceDate];
    // 1.1.2: chụp thêm xuống file chung (tối đa 15 giây một lần) để mục
    // trạng thái dò ở trang Cài đặt của máy đọc được số thật.
    static NSTimeInterval sLastFileDiag = 0;
    if (gLastDiagWrite - sLastFileDiag >= 15.0) {
        sLastFileDiag = gLastDiagWrite;
        @synchronized (ZUSPrefsFileLock()) {
            NSMutableDictionary *fp = [ZUSReadFilePrefs() mutableCopy];
            if (!fp) fp = [NSMutableDictionary dictionary];
            fp[ZUS_DIAG_BLOCKED_READ] = @(gBlockedRead);
            fp[ZUS_DIAG_BLOCKED_TYPE] = @(gBlockedTyping);
            fp[ZUS_DIAG_BLOCKED_DELIV] = @(gBlockedDelivered);
            fp[ZUS_DIAG_BLOCKED_RECALL] = @(gBlockedRecall);
            fp[ZUS_DIAG_LAST] = gLastEvent;
            if (gJournal) fp[ZUS_KEY_JOURNAL] = gJournal;
            [fp writeToFile:ZUSSharedPrefsPath() atomically:YES];
        }
    }
}

static void ZUSWriteDiagThrottled(void) {
    if ([NSDate timeIntervalSinceReferenceDate] - gLastDiagWrite < 2.0) return;
    ZUSWriteDiag();
}

// ---------------- Kiểm tra kiểu dữ liệu ----------------
// Kiểu trả về an toàn cho hàm thay thế trả long long: void, BOOL, mọi số nguyên
// và mọi con trỏ/object đều về qua thanh ghi x0 (void thì nơi gọi bỏ qua x0),
// nên giá trị gốc được giữ nguyên bit khi chuyển tiếp, chặn thì trả 0.
// Loại trừ: float/double (về qua thanh ghi s/d riêng) và struct/mảng/hợp —
// cơ chế trả khác hẳn, gặp là bỏ qua cửa đó.
// Bài học từ log 1.0.5: hai hàm đang nhập trả về B và Q đã bị cổng cũ (chỉ nhận
// void) từ chối oan — đó là nguyên nhân thật của vụ từ chối ở 1.0.4, không phải
// các ký tự định tính như đã đoán trước đây.
static BOOL ZUSReturnTypeIsSafe(const char *enc) {
    if (!enc) return NO;
    char c = enc[0];
    if (c == 'r' || c == 'n' || c == 'N' || c == 'o' || c == 'O' || c == 'R' || c == 'V') c = enc[1];
    return (c == 'v' || c == 'B' || c == 'c' || c == 'C' || c == 's' || c == 'S' ||
            c == 'i' || c == 'I' || c == 'l' || c == 'L' || c == 'q' || c == 'Q' ||
            c == '@' || c == '#' || c == ':' || c == '*' || c == '^');
}

// Hàm thường (tối đa 2 tham số thật): kiểu trả về phải qua được cổng trên và
// mọi tham số đều là con trỏ/số nguyên (đi qua thanh ghi, chuyển tiếp an toàn).
static BOOL ZUSEncodingIsSafe(Method m) {
    const char *enc = method_getTypeEncoding(m);
    if (!ZUSReturnTypeIsSafe(enc)) return NO;
    unsigned argc = method_getNumberOfArguments(m);
    if (argc < 2 || argc > 4) return NO;
    for (unsigned i = 2; i < argc; i++) {
        char t[64];
        method_getArgumentType(m, i, t, sizeof(t));
        char c = t[0];
        // Bỏ qua ký tự định tính của mã kiểu (const/in/out/byref...) nếu nó đứng
        // đầu mã kiểu của tham số: chúng chỉ là chú thích, không ảnh hưởng thanh ghi.
        if (c == 'r' || c == 'n' || c == 'N' || c == 'o' || c == 'O' || c == 'R' || c == 'V') c = t[1];
        if (c == '@' || c == '#' || c == ':' || c == 'i' || c == 'I' || c == 's' || c == 'S' ||
            c == 'l' || c == 'L' || c == 'q' || c == 'Q' || c == 'c' || c == 'C' || c == 'B' ||
            c == '*' || c == '^') continue;
        return NO;
    }
    return YES;
}

// Hàm nhiều tham số (3–6): trên ARM64 tham số nguyên/con trỏ đều nằm trọn
// trong thanh ghi 64-bit nên chuyển tiếp theo từng ô nhớ là an toàn — với điều kiện
// mã kiểu KHÔNG chứa float/double/struct/mảng/hợp/bitfield. Quét toàn bộ chuỗi mã
// kiểu: chỉ cho phép các ký tự của kiểu nguyên/con trỏ/chữ ký số, cộng '?' của
// tham số block (@?) — hai cửa lớp dữ liệu có tham số hoàn-tất dạng block.
static BOOL ZUSEncodingIsSafeN(Method m, int n) {
    const char *enc = method_getTypeEncoding(m);
    if (!ZUSReturnTypeIsSafe(enc)) return NO;
    if (method_getNumberOfArguments(m) != (unsigned)(n + 2)) return NO;
    for (const char *p = enc; *p; p++) {
        char c = *p;
        if (c == 'v' || c == '@' || c == ':' || c == '#' || c == 'i' || c == 'I' ||
            c == 's' || c == 'S' || c == 'l' || c == 'L' || c == 'q' || c == 'Q' ||
            c == 'c' || c == 'C' || c == 'B' || c == '*' || c == '^' || c == '?' ||
            c == 'r' || c == 'n' || c == 'N' || c == 'o' || c == 'O' || c == 'R' || c == 'V' ||
            (c >= '0' && c <= '9')) continue;
        return NO;
    }
    return YES;
}


// ----- 1.3.1: tiện ích lớp — image của Zalo + tìm lớp theo tên cuối -----
// Log 1.3.0: các vòng dò liệt kê MỌI lớp trong tiến trình nên bị lớp hệ
// thống của Apple ngập (HomeKit / MediaPlayer / Photos / CallKit...),
// lớp của chính Zalo không tới lượt trong giới hạn log. Từ 1.3.1 mọi
// vòng dò chỉ xét lớp thuộc image của app Zalo (binary chính + các
// framework nhúng trong Zalo.app). Lớp Swift có tên runtime dạng
// "Module.Tên" nên việc tìm lớp phải so theo thành phần cuối sau dấu
// chấm — objc_getClass("TênTrần") trả nil với lớp Swift.
static BOOL ZUSClassIsZaloImage(Class cls) {
    if (!cls) return NO;
    const char *img = class_getImageName(cls);
    if (!img) return NO;
    NSString *p = @(img);
    return [p containsString:@"/Zalo.app/"] || [p hasSuffix:@"/Zalo"];
}

static NSString *ZUSClassShortName(Class cls) {
    NSString *n = NSStringFromClass(cls) ?: @"";
    NSRange r = [n rangeOfString:@"." options:NSBackwardsSearch];
    return (r.location != NSNotFound) ? [n substringFromIndex:r.location + 1] : n;
}

static void ZUSCollectClassesNamed(NSString *shortName, NSMutableArray *out) {
    unsigned cc = 0;
    Class *classes = objc_copyClassList(&cc);
    for (unsigned i = 0; i < cc; i++) {
        if ([ZUSClassShortName(classes[i]) isEqualToString:shortName]) [out addObject:classes[i]];
    }
    free(classes);
}

// ---------------- Kho bản gốc ----------------
static NSMutableDictionary *gOrigs = nil; // "khoá" -> IMP gốc
static NSMutableDictionary *gCats = nil;  // "khoá" -> nhóm (1/2)

static NSString *ZUSKeyFor(Class cls, SEL sel, BOOL isClass) {
    return [NSString stringWithFormat:@"%@%@|%@", isClass ? @"+" : @"-", NSStringFromClass(cls), NSStringFromSelector(sel)];
}

// Đi dọc chuỗi class cha để tìm bản gốc đã móc (self có thể là class con của class đã móc).
static NSMutableSet *gCalledOnce = nil; // khoá của các cửa đã ghi "lần đầu được gọi"

static void ZUSFindOrigCat(id self, SEL _cmd, void **outOrig, int *outCat, NSString **outKey) {
    *outOrig = NULL; *outCat = 0;
    if (outKey) *outKey = nil;
    BOOL meta = class_isMetaClass(object_getClass(self));
    Class walk = meta ? (Class)self : object_getClass(self);
    while (walk) {
        NSString *k = ZUSKeyFor(walk, _cmd, meta);
        NSValue *v = nil; NSNumber *c = nil;
        @synchronized (gOrigs) { v = gOrigs[k]; c = gCats[k]; }
        if (v) { *outOrig = [v pointerValue]; *outCat = [c intValue]; if (outKey) *outKey = k; return; }
        walk = class_getSuperclass(walk);
    }
}

// Ghi đúng một dòng cho lần đầu mỗi cửa thật sự được gọi trong phiên chạy này —
// bằng chứng cửa nào nằm trên luồng mở đoạn chat, kể cả khi cửa đó được chuyển tiếp.
static void ZUSNoteCalledOnce(id self, SEL _cmd, NSString *key) {
    if (!key || !gCalledOnce) return;
    BOOL first = NO;
    @synchronized (gCalledOnce) {
        if (![gCalledOnce containsObject:key]) { [gCalledOnce addObject:key]; first = YES; }
    }
    if (first) ZUSLog(@"lần đầu được gọi: %@.%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd));
}


// ----- 1.1.7: kho tin đã thu hồi -----
// Mỗi lần một cửa chống thu hồi chặn thành công, cất nội dung tin (văn
// bản / đường link media) vào kho trong prefs để xem lại ở tab Dữ liệu,
// kể cả khi đoạn chat gốc đã trôi. Tối đa 200 tin gần nhất.
static NSString *ZUSStringField(id obj, NSArray *keys);
static id ZUSVaultTakeParser(__unsafe_unretained id item);
// 1.4.52 (a): khai báo trước cho khâu cất sớm tin đi ở
// vùng kho — cổng nhóm 4 (định nghĩa ở ZUSNoteBlocked
// phía dưới) và chuỗi trích mã tin (định nghĩa ở vùng
// pháp chứng 1.4.51, thân hàm ghi rõ chuỗi trích Y HỆT
// khâu cất kho).
static BOOL ZUSActiveForCat(int cat);
static NSString *ZUSRecallItemMessageID(__unsafe_unretained id item);

// 1.4.6: các object lồng một cấp trong item (bỏ qua kiểu nguyên
// thuỷ/tập hợp) — tin bị thu hồi thường bọc object tin/đoạn chat ở
// trong, nơi chứa mã người gửi và mã đoạn chat thật.
static NSArray *ZUSVaultEmbeddedObjects(__unsafe_unretained id item) {
    NSMutableArray *out = [NSMutableArray array];
    unsigned pc = 0;
    objc_property_t *pl = class_copyPropertyList(object_getClass(item), &pc);
    for (unsigned i = 0; i < pc && out.count < 12; i++) {
        NSString *pn = @(property_getName(pl[i]));
        id v = nil;
        @try { v = [item valueForKey:pn]; } @catch (NSException *e) {}
        if (!v) continue;
        if ([v isKindOfClass:[NSString class]] || [v isKindOfClass:[NSNumber class]] ||
            [v isKindOfClass:[NSURL class]] || [v isKindOfClass:[NSDate class]] ||
            [v isKindOfClass:[NSData class]] || [v isKindOfClass:[NSArray class]] ||
            [v isKindOfClass:[NSDictionary class]] || [v isKindOfClass:[NSSet class]]) continue;
        [out addObject:@[pn, v]];
    }
    if (pl) free(pl);
    return out;
}

// 1.4.6: dump cấu trúc THẬT của item bị thu hồi — toàn bộ tên thuộc
// tính/ivar + giá trị các trường định danh. Bằng chứng để nối tên
// đúng khoá thay cho đoán tên (log 1.4.0: cả ba trường tên đều trống
// vì lưới khoá đoán không trúng thuộc tính nào của đời Zalo này).
static void ZUSVaultDumpObject(__unsafe_unretained id obj, NSString *label, int idx) {
    if (!obj) return;
    Class cls = object_getClass(obj);
    NSMutableArray *names = [NSMutableArray array];
    unsigned pc = 0;
    objc_property_t *pl = class_copyPropertyList(cls, &pc);
    for (unsigned i = 0; i < pc; i++) [names addObject:@(property_getName(pl[i]))];
    if (pl) free(pl);
    NSMutableArray *ivars = [NSMutableArray array];
    unsigned ic = 0;
    Ivar *il = class_copyIvarList(cls, &ic);
    for (unsigned i = 0; i < ic; i++) [ivars addObject:@(ivar_getName(il[i]))];
    if (il) free(il);
    ZUSLog(@"kho dump #%d %@: lớp %@ — thuộc tính (%u): %@", idx, label, NSStringFromClass(cls), pc, [names componentsJoinedByString:@", "]);
    if (ivars.count) ZUSLog(@"kho dump #%d %@: ivar (%lu): %@", idx, label, (unsigned long)ivars.count, [ivars componentsJoinedByString:@", "]);
    NSMutableArray *ids = [NSMutableArray array];
    for (NSString *pn in names) {
        NSString *l = [pn lowercaseString];
        if (!([l containsString:@"uid"] || [l containsString:@"from"] || [l containsString:@"sender"] ||
              [l containsString:@"thread"] || [l containsString:@"owner"] || [l containsString:@"author"] ||
              [l containsString:@"user"] || [l containsString:@"group"] || [l containsString:@"type"] ||
              [l hasSuffix:@"id"] || [l isEqualToString:@"id"])) continue;
        id v = nil;
        @try { v = [obj valueForKey:pn]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]]) [ids addObject:[NSString stringWithFormat:@"%@='%@'", pn, [(NSString *)v length] > 40 ? [[(NSString *)v substringToIndex:40] stringByAppendingString:@"…"] : v]];
        else if ([v isKindOfClass:[NSNumber class]]) [ids addObject:[NSString stringWithFormat:@"%@=%@", pn, v]];
        else if (v) [ids addObject:[NSString stringWithFormat:@"%@=(%@)", pn, NSStringFromClass([v class])]];
        if (ids.count >= 25) break;
    }
    if (ids.count) ZUSLog(@"kho dump #%d %@: định danh — %@", idx, label, [ids componentsJoinedByString:@", "]);
}

// 1.4.23: dump SÂU phục vụ vụ định danh kho — máy trích xuất hiện
// tại chỉ nhìn thuộc tính của LỚP LÁ (MessageTableItem chỉ khai
// đúng 1 thuộc tính) nên tên người gửi/đoạn chat luôn trống. Dump
// này đi hết CHUỖI LỚP CHA của đối tượng: từng tầng liệt kê thuộc
// tính + ivar khai tại tầng đó, giá trị các ivar kiểu đối tượng và
// giá trị các thuộc tính dạng định danh — nơi dữ kiện thật có thể
// nằm. Áp cả cho item lẫn đối tượng parser (xem ZUSVaultStashParser).
static NSString *ZUSVaultDeepValue(__unsafe_unretained id v) {
    if (!v) return @"(nil)";
    if ([v isKindOfClass:[NSString class]]) {
        NSString *s = (NSString *)v;
        return [NSString stringWithFormat:@"'%@'", s.length > 60 ? [[s substringToIndex:60] stringByAppendingString:@"…"] : s];
    }
    if ([v isKindOfClass:[NSNumber class]]) return [(NSNumber *)v stringValue];
    return NSStringFromClass(object_getClass(v)) ?: @"?";
}

// 1.4.28: bóc một giá trị mã định danh về NSString — giá
// trị có thể là NSString/NSNumber (đường thẳng) hoặc OBJECT
// BỌC như class MessageId của Zalo 26.11 (log 2026-12-03:
// dò in ra "messageId=MessageId" — DeepValue chỉ in tên
// class cho object lạ, và cả hai lưới trích mã của kho đều
// chỉ nhận chữ/số nên trượt). Với object bọc: thử lần lượt
// stringValue → longLongValue → khoá "value" (một cấp).
static NSString *ZUSVaultUnwrapID(__unsafe_unretained id v) {
    if (!v) return nil;
    if ([v isKindOfClass:[NSString class]]) {
        NSString *s = (NSString *)v;
        return s.length ? s : nil;
    }
    if ([v isKindOfClass:[NSNumber class]]) return [(NSNumber *)v stringValue];
    if ([v respondsToSelector:@selector(stringValue)]) {
        NSString *s = ((NSString *(*)(id, SEL))objc_msgSend)(v, @selector(stringValue));
        if ([s isKindOfClass:[NSString class]] && s.length) return s;
    }
    if ([v respondsToSelector:@selector(longLongValue)]) {
        long long n = ((long long (*)(id, SEL))objc_msgSend)(v, @selector(longLongValue));
        if (n != 0) return [NSString stringWithFormat:@"%lld", n];
    }
    @try {
        id inner = [v valueForKey:@"value"];
        if ([inner isKindOfClass:[NSString class]] && [(NSString *)inner length]) return (NSString *)inner;
        if ([inner isKindOfClass:[NSNumber class]]) return [(NSNumber *)inner stringValue];
    } @catch (NSException *e) {}
    return nil;
}

// 1.4.28: lấy mã định danh THẬT từ entity — thử lần lượt
// messageId (bóc vỏ), globalId, clientId, msgId, messageID.
static NSString *ZUSVaultEntityID(__unsafe_unretained id entity) {
    if (!entity) return nil;
    static NSArray *eKeys = nil;
    if (!eKeys) eKeys = @[@"messageId", @"globalId", @"clientId", @"msgId", @"messageID"];
    for (NSString *k in eKeys) {
        id v = nil;
        @try { v = [entity valueForKey:k]; } @catch (NSException *e) {}
        NSString *s = ZUSVaultUnwrapID(v);
        if (s.length) return s;
    }
    return nil;
}

static void ZUSVaultDumpChain(__unsafe_unretained id obj, NSString *label, int idx) {
    if (!obj) { ZUSLog(@"kho dump sâu #%d %@: (không có đối tượng)", idx, label); return; }
    Class c = object_getClass(obj);
    int depth = 0;
    while (c && depth < 8) {
        unsigned pc = 0;
        objc_property_t *pl = class_copyPropertyList(c, &pc);
        NSMutableArray *pnames = [NSMutableArray array];
        for (unsigned i = 0; i < pc; i++) [pnames addObject:@(property_getName(pl[i]))];
        if (pl) free(pl);
        unsigned ic = 0;
        Ivar *il = class_copyIvarList(c, &ic);
        NSMutableArray *inames = [NSMutableArray array];
        NSMutableArray *ivals = [NSMutableArray array];
        for (unsigned i = 0; i < ic; i++) {
            const char *nm = ivar_getName(il[i]);
            const char *te = ivar_getTypeEncoding(il[i]);
            [inames addObject:@(nm)];
            if (te && te[0] == '@' && ivals.count < 25) {
                id v = nil;
                @try { v = object_getIvar(obj, il[i]); } @catch (NSException *e) {}
                if (v) [ivals addObject:[NSString stringWithFormat:@"%s=%@", nm, ZUSVaultDeepValue(v)]];
            }
        }
        if (il) free(il);
        ZUSLog(@"kho dump sâu #%d %@ tầng %d %@: thuộc tính (%u): %@", idx, label, depth, NSStringFromClass(c), pc, [pnames componentsJoinedByString:@", "]);
        if (inames.count) ZUSLog(@"kho dump sâu #%d %@ tầng %d: ivar (%lu): %@", idx, label, depth, (unsigned long)inames.count, [inames componentsJoinedByString:@", "]);
        if (ivals.count) ZUSLog(@"kho dump sâu #%d %@ tầng %d: giá trị ivar — %@", idx, label, depth, [ivals componentsJoinedByString:@", "]);
        NSMutableArray *ids = [NSMutableArray array];
        for (NSString *pn in pnames) {
            NSString *l = [pn lowercaseString];
            if (!([l containsString:@"uid"] || [l containsString:@"from"] || [l containsString:@"sender"] ||
                  [l containsString:@"thread"] || [l containsString:@"owner"] || [l containsString:@"author"] ||
                  [l containsString:@"user"] || [l containsString:@"group"] || [l containsString:@"name"] ||
                  [l containsString:@"type"] || [l hasSuffix:@"id"] || [l isEqualToString:@"id"])) continue;
            id v = nil;
            @try { v = [obj valueForKey:pn]; } @catch (NSException *e) {}
            if (v) [ids addObject:[NSString stringWithFormat:@"%@=%@", pn, ZUSVaultDeepValue(v)]];
            if (ids.count >= 20) break;
        }
        if (ids.count) ZUSLog(@"kho dump sâu #%d %@ tầng %d: định danh — %@", idx, label, depth, [ids componentsJoinedByString:@", "]);
        c = class_getSuperclass(c);
        depth++;
    }
}

// 1.4.25: dò ENTITY đi cùng item bị thu hồi — phía ZolaRK đọc
// định danh trên entity (item.chatEntity) chứ không đọc trên
// item: messageId, originTextRecallMsg (văn bản gốc trước thu
// hồi do chính Zalo giữ), cờ _isRecallDelByMySelf (tin mình tự
// thu hồi). Dump chạy ở ĐẦU ZUSVaultCapture, TRƯỚC bước khử
// trùng — lần thu hồi nào cũng để lại dấu vết, kể cả lần bị
// coi là trùng. Chỉ ghi log, ngân sách 4 lần đầu mỗi phiên.
static id ZUSVaultEntityOfItem(__unsafe_unretained id item) {
    if (!item) return nil;
    SEL sel = @selector(chatEntity);
    if ([item respondsToSelector:sel]) {
        return ((id (*)(id, SEL))objc_msgSend)(item, sel);
    }
    id v = nil;
    @try { v = [item valueForKey:@"chatEntity"]; } @catch (NSException *e) {}
    return v;
}

static void ZUSVaultProbeEntity(__unsafe_unretained id item, int idx) {
    __unsafe_unretained id entity = ZUSVaultEntityOfItem(item);
    if (!entity) {
        ZUSLog(@"dò gộp: entity #%d — item %@ KHÔNG có chatEntity", idx, NSStringFromClass(object_getClass(item)));
        return;
    }
    ZUSLog(@"dò gộp: entity #%d — item %@ → entity %@", idx, NSStringFromClass(object_getClass(item)), NSStringFromClass(object_getClass(entity)));
    static NSArray *probeKeys = nil;
    if (!probeKeys) probeKeys = @[@"messageId", @"message", @"originTextRecallMsg", @"mediatype", @"mediaId", @"threadId", @"groupId", @"fromUid", @"senderId"];
    NSMutableArray *parts = [NSMutableArray array];
    for (NSString *k in probeKeys) {
        id v = nil;
        @try { v = [entity valueForKey:k]; } @catch (NSException *e) {}
        [parts addObject:[NSString stringWithFormat:@"%@=%@", k, ZUSVaultDeepValue(v)]];
    }
    ZUSLog(@"dò gộp: entity #%d trường — %@", idx, [parts componentsJoinedByString:@", "]);
    // 1.4.28: in các mã đã BÓC VỎ (messageId object bọc /
    // globalId / clientId) để đối chiếu khoá chống trùng.
    {
        NSMutableArray *idParts = [NSMutableArray array];
        for (NSString *k in @[@"messageId", @"globalId", @"clientId"]) {
            id v = nil;
            @try { v = [entity valueForKey:k]; } @catch (NSException *e) {}
            [idParts addObject:[NSString stringWithFormat:@"%@=%@", k, ZUSVaultUnwrapID(v) ?: @"(trống)"]];
        }
        ZUSLog(@"dò gộp: entity #%d mã bóc vỏ — %@", idx, [idParts componentsJoinedByString:@", "]);
    }
    // ivar _isRecallDelByMySelf có thể khai ở bất kỳ tầng nào
    // của chuỗi lớp cha — quét cả chuỗi, thấy thì đọc giá trị.
    BOOL found = NO;
    Class ec = object_getClass(entity);
    int edepth = 0;
    while (ec && edepth < 8 && !found) {
        unsigned ic = 0;
        Ivar *il = class_copyIvarList(ec, &ic);
        for (unsigned i = 0; i < ic; i++) {
            if ([@(ivar_getName(il[i])) isEqualToString:@"_isRecallDelByMySelf"]) {
                id v = nil;
                @try { v = object_getIvar(entity, il[i]); } @catch (NSException *e) {}
                ZUSLog(@"dò gộp: entity #%d _isRecallDelByMySelf — CÓ ở tầng %@, giá trị %@", idx, NSStringFromClass(ec), ZUSVaultDeepValue(v));
                found = YES;
                break;
            }
        }
        if (il) free(il);
        ec = class_getSuperclass(ec);
        edepth++;
    }
    if (!found) ZUSLog(@"dò gộp: entity #%d _isRecallDelByMySelf — KHÔNG thấy trong chuỗi lớp cha", idx);
    ZUSVaultDumpChain(entity, @"entity", idx);
}

// 1.4.47: ĐỒNG BỘ LUỒNG CHO KHO THU HỒI — bằng
// chứng .ips 2026-12-06 17:54:20: Zalo văng
// EXC_BAD_ACCESS tại 0x78 trên luồng phụ xử lý
// loạt tin (dispatch_apply), ngăn xếp Zalo →
// ZUS → setObject:forKeyedSubscript: — các cửa
// thu hồi chạy SONG SONG trên nhiều luồng phụ
// mà kho (từ điển parser đi cùng gVaultParsers
// + vòng đọc–sửa–ghi kho trong prefs) không hề
// có khoá: hai luồng cùng ghi một từ điển
// NSMutableDictionary là đủ làm nó ghi vào vùng
// nhớ đã giải phóng. Nay MỌI lần chạm vào kho
// (cất parser, lấy parser, cất tin) đều chạy
// qua MỘT hàng đợi nối tiếp riêng của kho;
// đang ở trên chính hàng đợi đó thì chạy thẳng
// (khoá specific — chống kẹt khi hàm cất tin
// gọi hàm lấy parser lồng nhau). Hành vi cất
// giữ nguyên từng dòng: cùng khoá, cùng nội
// dung, cùng giới hạn, cùng các dòng log — chỉ
// thêm tính nối tiếp giữa các luồng.
static char kZUSVaultQueueKey;
static dispatch_queue_t ZUSVaultQueue(void) {
    static dispatch_queue_t q = NULL;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        q = dispatch_queue_create("com.anhdang.zus.vault", DISPATCH_QUEUE_SERIAL);
        dispatch_queue_set_specific(q, &kZUSVaultQueueKey, &kZUSVaultQueueKey, NULL);
        ZUSLog(@"kho thu hồi: đồng bộ luồng đã bật (mọi ghi/đọc qua hàng đợi nối tiếp)");
    });
    return q;
}
static void ZUSVaultSync(dispatch_block_t block) {
    if (dispatch_get_specific(&kZUSVaultQueueKey)) { block(); return; }
    dispatch_sync(ZUSVaultQueue(), block);
}

static void ZUSVaultCaptureImpl(__unsafe_unretained id item) {
    @try {
        // 1.4.25: đếm lượt cất + dò entity TRƯỚC mọi nhánh
        // thoát (kể cả nhánh rỗng/trùng) — 4 lượt đầu dump
        // entity, 12 lượt đầu ghi kết quả cất. Chỉ ghi log.
        static int capSeq = 0;
        capSeq++;
        static int entProbeCount = 0;
        if (entProbeCount < 4) {
            entProbeCount++;
            ZUSVaultProbeEntity(item, entProbeCount);
        }
        // 1.4.26: chữa kho — entity là nơi giữ định danh thật
        // của tin (bằng chứng từ bộ ZolaRK); lấy sẵn ở đây để
        // các lưới trích bên dưới LẤP CHỖ TRỐNG (chỉ lấp,
        // không đè kết quả lưới cũ đã trích được).
        __unsafe_unretained id vaultEntity = ZUSVaultEntityOfItem(item);
        static NSArray *textKeys = nil;
        if (!textKeys) textKeys = @[@"content", @"text", @"message", @"messageText", @"title"];
        NSString *text = nil;
        for (NSString *k in textKeys) {
            id v = nil;
            @try { v = [item valueForKey:k]; } @catch (NSException *e) {}
            if ([v isKindOfClass:[NSString class]] && [v length]) { text = v; break; }
        }
        // 1.4.26: item không trích được chữ thì lấy chữ gốc từ
        // entity — originTextRecallMsg là nơi Zalo giữ nội
        // dung trước khi thu hồi (bỏ qua nếu nó đã là dòng
        // thông báo thu hồi).
        if (!text.length && vaultEntity) {
            for (NSString *k in @[@"originTextRecallMsg", @"message"]) {
                id v = nil;
                @try { v = [vaultEntity valueForKey:k]; } @catch (NSException *e) {}
                if ([v isKindOfClass:[NSString class]] && [v length] &&
                    ![v containsString:@"đã được thu hồi"] &&
                    ![v containsString:@"has been recalled"]) { text = v; break; }
            }
        }
        static NSArray *urlKeys = nil;
        if (!urlKeys) urlKeys = @[@"mediaURL", @"mediaUrl", @"url", @"link", @"originURL", @"originUrl", @"hdURL", @"hdUrl", @"fileURL", @"videoURL", @"videoUrl", @"photoURL", @"imageURL", @"imageUrl"];
        NSString *url = nil;
        for (NSString *k in urlKeys) {
            id v = nil;
            @try { v = [item valueForKey:k]; } @catch (NSException *e) {}
            if ([v isKindOfClass:[NSString class]] && [v hasPrefix:@"http"]) { url = v; break; }
            if ([v isKindOfClass:[NSURL class]]) { url = [(NSURL *)v absoluteString]; break; }
        }
        if (!text.length && !url.length) {
            static BOOL logged = NO;
            if (!logged) { logged = YES; ZUSLog(@"kho thu hồi: cửa thu hồi chạy nhưng chưa trích được nội dung từ %@ — kho chỉ cất được khi trích trúng", NSStringFromClass([item class])); }
            if (capSeq <= 12) ZUSLog(@"kho dò: lần cất #%d → RỖNG (không trích được nội dung/link trên %@)", capSeq, NSStringFromClass(object_getClass(item)));
            return;
        }
        // 1.3.0 chống trùng: vòng đồng bộ của Zalo chạy lại parser cho các
        // tin đã thu hồi cũ — bản 1.1.7 cất trùng tới 1.255 mục rác, đẩy tin
        // thu hồi thật trôi khỏi kho (giới hạn 200). Mỗi tin lấy một mã định
        // danh (nếu trích được) làm khoá trùng; không có mã thì dùng cặp
        // nội dung + link.
        static NSArray *idKeys = nil;
        if (!idKeys) idKeys = @[@"messageId", @"msgId", @"globalId", @"globalMsgId", @"msgGlobalId", @"clientId", @"messageID", @"id"];
        NSString *mid = nil;
        for (NSString *k in idKeys) {
            id v = nil;
            @try { v = [item valueForKey:k]; } @catch (NSException *e) {}
            if ([v isKindOfClass:[NSString class]] && [v length]) { mid = v; break; }
            if ([v isKindOfClass:[NSNumber class]]) { mid = [v stringValue]; break; }
        }
        // 1.4.26: khoá trùng ưu tiên MÃ TIN THẬT từ entity —
        // đây chính là điểm mù ở 1.4.24: không có mã tin, khoá
        // dự phòng (nội dung|link avatar) va nhau khiến tin
        // thu hồi mới bị coi là trùng và bị nuốt mất.
        if (!mid.length && vaultEntity) {
            id v = nil;
            @try { v = [vaultEntity valueForKey:@"messageId"]; } @catch (NSException *e) {}
            if ([v isKindOfClass:[NSString class]] && [v length]) mid = v;
            else if ([v isKindOfClass:[NSNumber class]]) mid = [v stringValue];
        }
        // 1.4.28: đoạn lấp ở trên chỉ nhận chữ/số — mà
        // messageId của entity là OBJECT BỌC (xem
        // ZUSVaultUnwrapID) nên vẫn trượt; thử tiếp bằng bộ
        // bóc vỏ + globalId/clientId của entity.
        if (!mid.length && vaultEntity) {
            NSString *eid = ZUSVaultEntityID(vaultEntity);
            if (eid.length) mid = eid;
        }
        // 1.3.1: URL media cua Zalo la URL ky ten (query key=/time= thay
        // moi lan cap lai) — khoa trung phai dung phan duong dan truoc
        // dau "?" thi moi nhan ra cung mot tin o cac lan parse sau.
        NSString *urlKey = url ?: @"";
        NSRange qr = [urlKey rangeOfString:@"?"];
        if (qr.location != NSNotFound) urlKey = [urlKey substringToIndex:qr.location];
        NSString *dkey = mid.length ? [@"id:" stringByAppendingString:mid]
                                    : [NSString stringWithFormat:@"tx:%@|%@", text ?: @"", urlKey];
        NSMutableArray *vault = [NSMutableArray array];
        id old = ZUSReadObject(ZUS_KEY_VAULT);
        if ([old isKindOfClass:[NSArray class]]) [vault addObjectsFromArray:old];
        for (NSDictionary *e in vault) {
            if ([e[@"dkey"] isEqualToString:dkey]) {
                static int dupLog = 0;
                if (dupLog++ < 5) ZUSLog(@"kho thu hồi: bỏ qua tin trùng (khoá %@)", dkey);
                if (capSeq <= 12) ZUSLog(@"kho dò: lần cất #%d → TRÙNG (khoá %@)", capSeq, dkey.length > 60 ? [[dkey substringToIndex:60] stringByAppendingString:@"…"] : dkey);
                return;
            }
        }
        // 1.3.5: trích thêm tên người gửi (nếu item có) để thẻ kho hiện
        // đúng người trong chat nhóm; không có thì fallback tên đoạn chat.
        static NSArray *senderKeys = nil;
        if (!senderKeys) senderKeys = @[@"senderName", @"fromName", @"displayName", @"authorName", @"userName", @"sender", @"fromUserName", @"name"];
        NSString *sender = nil;
        for (NSString *k in senderKeys) {
            id v = nil;
            @try { v = [item valueForKey:k]; } @catch (NSException *e) {}
            if ([v isKindOfClass:[NSString class]] && [v length] && [v length] <= 80) { sender = v; break; }
        }
        // 1.3.9: trích tên ĐOẠN CHAT + mã đoạn chat từ chính đối tượng
        // của tin bị thu hồi (bản cũ lưu tên đoạn chat ĐANG MỞ — sai khi
        // thu hồi xảy ra ở đoạn chat khác). Thử object cuộc trò chuyện
        // lồng trong item, rồi các khoá phẳng; tên người gửi thử thêm
        // qua object người gửi. 5 lần đầu ghi log để đối chiếu máy thật.
        NSString *chatName = nil;
        NSString *threadId = nil;
        static NSArray *convObjKeys = nil;
        if (!convObjKeys) convObjKeys = @[@"conversation", @"chat", @"thread", @"conversationModel", @"chatModel", @"threadModel"];
        static NSArray *convNameKeys = nil;
        if (!convNameKeys) convNameKeys = @[@"name", @"title", @"displayName", @"groupName", @"threadName", @"chatName"];
        static NSArray *tidKeys = nil;
        if (!tidKeys) tidKeys = @[@"threadId", @"conversationId", @"chatId", @"threadID", @"id"];
        id conv = nil;
        for (NSString *k in convObjKeys) {
            @try { conv = [item valueForKey:k]; } @catch (NSException *e) {}
            if (conv) break;
        }
        if (conv) {
            for (NSString *k in convNameKeys) {
                id v = nil;
                @try { v = [conv valueForKey:k]; } @catch (NSException *e) {}
                if ([v isKindOfClass:[NSString class]] && [v length] && [v length] <= 80) { chatName = v; break; }
            }
            for (NSString *k in tidKeys) {
                id v = nil;
                @try { v = [conv valueForKey:k]; } @catch (NSException *e) {}
                if ([v isKindOfClass:[NSString class]] && [v length]) { threadId = v; break; }
                if ([v isKindOfClass:[NSNumber class]]) { threadId = [v stringValue]; break; }
            }
        }
        if (!threadId) {
            for (NSString *k in tidKeys) {
                id v = nil;
                @try { v = [item valueForKey:k]; } @catch (NSException *e) {}
                if ([v isKindOfClass:[NSString class]] && [v length]) { threadId = v; break; }
                if ([v isKindOfClass:[NSNumber class]]) { threadId = [v stringValue]; break; }
            }
        }
        if (!sender) {
            static NSArray *senderObjKeys = nil;
            if (!senderObjKeys) senderObjKeys = @[@"sender", @"fromUser", @"user", @"senderUser", @"author", @"from"];
            for (NSString *k in senderObjKeys) {
                id so = nil;
                @try { so = [item valueForKey:k]; } @catch (NSException *e) {}
                if (!so || [so isKindOfClass:[NSString class]]) continue;
                for (NSString *nk in convNameKeys) {
                    id v = nil;
                    @try { v = [so valueForKey:nk]; } @catch (NSException *e) {}
                    if ([v isKindOfClass:[NSString class]] && [v length] && [v length] <= 80) { sender = v; break; }
                }
                if (sender) break;
            }
        }
        // 1.4.6: lưới khoá RỘNG trên item + các object lồng một cấp,
        // chỉ lấp chỗ trống lưới khoá cũ để lại: mã người gửi (lưu
        // riêng 'suid' để thẻ kho tra tên trong danh bạ lúc hiển
        // thị), mã đoạn, tên nhóm, bằng chứng nhóm/cá nhân.
        NSString *senderUid = nil;
        NSString *gtype = nil;
        {
            NSMutableArray *cands = [NSMutableArray arrayWithObject:item];
            // 1.4.26: entity đứng ngay sau item trong lưới rộng
            // — mã người gửi / mã đoạn / tên nhóm đọc từ đây.
            if (vaultEntity) [cands addObject:vaultEntity];
            for (NSArray *pair in ZUSVaultEmbeddedObjects(item)) [cands addObject:pair[1]];
            static NSArray *suidKeys = nil;
            if (!suidKeys) suidKeys = @[@"fromUid", @"senderUid", @"senderId", @"senderID", @"fromUserId", @"fromUserID", @"ownerId", @"authorId", @"fromId", @"uid", @"userId", @"userid", @"userID", @"sender_id", @"from_uid"];
            for (id c in cands) {
                NSString *v = ZUSStringField(c, suidKeys);
                if (v.length) { senderUid = v; break; }
            }
            if (!threadId) {
                static NSArray *tidKeys2 = nil;
                if (!tidKeys2) tidKeys2 = @[@"threadID", @"thread_id", @"conversationID", @"chatID", @"groupId", @"groupID", @"toUid", @"toId", @"receiverId"];
                for (id c in cands) {
                    NSString *v = ZUSStringField(c, tidKeys2);
                    if (v.length) { threadId = v; break; }
                }
            }
            if (!chatName) {
                for (id c in cands) {
                    if (c == item) continue;
                    NSString *v = ZUSStringField(c, @[@"groupName"]);
                    if (v.length && v.length <= 80) { chatName = v; gtype = @"group"; break; }
                }
            }
            if (!chatName) {
                static NSArray *chatKeys2 = nil;
                if (!chatKeys2) chatKeys2 = @[@"conversationName", @"chatName", @"threadName", @"title", @"name"];
                for (id c in cands) {
                    if (c == item) continue;
                    NSString *v = ZUSStringField(c, chatKeys2);
                    if (v.length && v.length <= 80) { chatName = v; break; }
                }
            }
            for (id c in cands) {
                id gv = nil;
                @try { gv = [c valueForKey:@"isGroup"]; } @catch (NSException *e) {}
                if ([gv isKindOfClass:[NSNumber class]]) { gtype = [gv boolValue] ? @"group" : @"single"; break; }
            }
        }
        // 1.4.6: dump cấu trúc thật của item (3 lần đầu mỗi phiên).
        static int vaultDumpCount = 0;
        if (vaultDumpCount < 3) {
            vaultDumpCount++;
            ZUSVaultDumpObject(item, @"item", vaultDumpCount);
            for (NSArray *pair in ZUSVaultEmbeddedObjects(item)) {
                ZUSVaultDumpObject(pair[1], [NSString stringWithFormat:@"lồng '%@'", pair[0]], vaultDumpCount);
            }
            // 1.4.23: dump sâu chuỗi lớp cha của item + parser đi cùng.
            ZUSVaultDumpChain(item, @"chuỗi item", vaultDumpCount);
            __unsafe_unretained id parser = ZUSVaultTakeParser(item);
            if (parser) ZUSVaultDumpChain(parser, @"parser", vaultDumpCount);
            else ZUSLog(@"kho dump sâu #%d: không bắt được parser đi cùng tin này", vaultDumpCount);
        }
        static int capLog = 0;
        if (capLog++ < 5) ZUSLog(@"kho thu hồi: trích tên — đoạn '%@', người gửi '%@', mã đoạn %@, mã người gửi %@, loại %@", chatName ?: @"(trống)", sender ?: @"(trống)", threadId ?: @"(trống)", senderUid ?: @"(trống)", gtype ?: @"(chưa rõ)");
        NSDateFormatter *tf = [[NSDateFormatter alloc] init];
        tf.dateFormat = @"dd/MM HH:mm";
        [vault insertObject:@{@"time": [tf stringFromDate:[NSDate date]],
                              @"chat": chatName ?: (gZUSCurrentThreadName ?: @""),
                              @"thread": threadId ?: @"",
                              @"sender": sender ?: @"",
                              @"suid": senderUid ?: @"",
                              @"gtype": gtype ?: @"",
                              @"text": text ?: @"",
                              @"url": url ?: @"",
                              @"dkey": dkey} atIndex:0];
        while (vault.count > 200) [vault removeLastObject];
        ZUSWriteSharedValue(ZUS_KEY_VAULT, vault);
        if (capSeq <= 12) ZUSLog(@"kho dò: lần cất #%d → CẤT MỚI (khoá %@)", capSeq, dkey.length > 60 ? [[dkey substringToIndex:60] stringByAppendingString:@"…"] : dkey);
        ZUSLog(@"kho thu hồi: đã cất 1 tin (văn bản %lu ký tự, link %@, khoá %@)", (unsigned long)text.length, url.length ? @"có" : @"không", dkey.length > 60 ? [[dkey substringToIndex:60] stringByAppendingString:@"…"] : dkey);
    } @catch (NSException *e) {
        ZUSLog(@"kho thu hồi: lỗi cất tin: %@", e.name);
    }
}

// 1.4.47: cửa vào DUY NHẤT của khâu cất tin —
// toàn thân cất (đếm lượt, trích, khử trùng,
// đọc–sửa–ghi kho) chạy nối tiếp trên hàng
// đợi của kho; thân gốc giữ nguyên từng dòng
// trong ZUSVaultCaptureImpl ở trên.
static void ZUSVaultCapture(__unsafe_unretained id item) {
    ZUSVaultSync(^{ ZUSVaultCaptureImpl(item); });
}

// ----- 1.4.52 (a): CẤT SỚM TIN ĐI QUA CỬA HIỂN THỊ -----
// Chẩn đoán (đối chiếu code + log ZUS11 của 1.4.51):
// khâu cất kho ZUSVaultCapture CHỈ có một điểm gọi —
// ZUSNoteBlocked, khi một cửa thu hồi (nhóm 4) bị chặn
// trên một *TableItem. Trong khâu cất KHÔNG có điều
// kiện người gửi nào; điểm mù nằm ở ĐIỂM GỌI: kho chỉ
// cất ở thời điểm thu hồi/nạp lại. Tin mình vừa gửi rồi
// thu hồi ngay trong cùng một phiên mở đoạn chat không
// hề qua điểm gọi đó khi nội dung còn nguyên — tới lúc
// cửa parser thu hồi chạy (log ZUS11: 21:22:15) thì cửa
// entity updateUndoMessageContent: đã chạy gốc trước
// (lớp viết-lại cố ý cho qua với tin tự thu hồi) và nội
// dung trên item đã bị thay, khâu cất trích rỗng, im
// lặng trả về (đúng như log: không có dòng cất nào ở
// 21:22:15). Bù lại, cửa hiển thị ô chat
// ALChatTableItemCell.displayTalkTableItem:should-
// RetryDownload: chạy cho MỌI tin ngay khi bong bóng
// hiện lên — kể cả tin mình vừa gửi, khi nội dung và
// mã tin còn nguyên vẹn.
// Cách làm: móc RIÊNG thứ ba trên đúng cửa hiển thị đó
// (hai móc sẵn có — hiển thị của lớp viết-lại và săn
// bong bóng của pháp chứng 1.4.51 — giữ nguyên từng
// dòng), cùng mẫu kiểm chữ ký "@B" như hai móc đó:
// gọi gốc trước, rồi CẤT SỚM qua đúng
// ZUSVaultCaptureImpl — cùng chuỗi trích mã (mã in ở
// dòng log dưới đây lấy từ ZUSRecallItemMessageID,
// chuỗi trích được ghi rõ là Y HỆT khâu cất kho; cửa
// viết-lại bóc mã entity bằng ZUSRewriteMessageId —
// unwrap messageId, hụt thì ZUSVaultEntityID — và
// trên Zalo 26.x messageId của entity là OBJECT BỌC
// nên cả khâu cất lẫn chuỗi trích đều phải rơi về
// ZUSVaultEntityID: khoá cất của tin đi KHỚP khoá cửa
// viết-lại sẽ tra), cùng kho prefs, cùng hàng đợi nối
// tiếp của kho (kỷ luật 1.4.47), cùng trần 200 và khử
// trùng của khâu cất gốc. CHỈ tin chữ: lọc trước bằng
// lưới khoá chữ của khâu cất (kèm bản dự phòng trên
// entity), loại chữ đã là dòng thông báo thu hồi, và
// entity có mediatype khác 0 thì bỏ (media nằm ngoài
// vòng này). Mỗi mã tin chỉ thử cất sớm MỘT lần mỗi
// phiên (tập nhớ trong bộ nhớ, khoá @synchronized
// trên khoá riêng như sổ của lớp viết-lại ở 1.4.47)
// để cuộn danh sách không dội khâu cất. Cất mới thật
// (trước chưa có khoá đó trong kho, sau có và nằm ở
// đầu kho) thì ghi dòng riêng "đã cất 1 tin đi" —
// đường cất sớm này tồn tại vì tin đi; tin đến đã có
// đường parser lo nên trong thực tế dòng này là dấu
// vết của tin đi vừa gửi (một tin đến chưa từng được
// cất mà lần đầu hiện lên cũng có thể sinh dòng này —
// khi đó nó vẫn là cất sớm qua cửa hiển thị).
static NSObject *ZUSOutgoingStashLock(void) {
    static NSObject *lock = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ lock = [[NSObject alloc] init]; });
    return lock;
}
static NSMutableSet *gOutgoingStashTried = nil;

static NSString *ZUSOutgoingItemText(__unsafe_unretained id item) {
    static NSArray *textKeys = nil;
    if (!textKeys) textKeys = @[@"content", @"text", @"message", @"messageText", @"title"];
    for (NSString *k in textKeys) {
        id v = nil;
        @try { v = [item valueForKey:k]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]] && [v length]) return v;
    }
    __unsafe_unretained id entity = ZUSVaultEntityOfItem(item);
    if (entity) {
        for (NSString *k in @[@"originTextRecallMsg", @"message"]) {
            id v = nil;
            @try { v = [entity valueForKey:k]; } @catch (NSException *e) {}
            if ([v isKindOfClass:[NSString class]] && [v length]) return v;
        }
    }
    return nil;
}

static void ZUSOutgoingStashTry(__unsafe_unretained id item) {
    if (!item) return;
    if (!ZUSActiveForCat(4)) return;
    if (![NSStringFromClass(object_getClass(item)) containsString:@"TableItem"]) return;
    NSString *mid = ZUSRecallItemMessageID(item);
    if (!mid.length) return;
    @synchronized (ZUSOutgoingStashLock()) {
        if (!gOutgoingStashTried) gOutgoingStashTried = [NSMutableSet set];
        if ([gOutgoingStashTried containsObject:mid]) return;
        [gOutgoingStashTried addObject:mid];
    }
    NSString *text = ZUSOutgoingItemText(item);
    if (!text.length) return;
    if ([text containsString:@"đã được thu hồi"] ||
        [text containsString:@"đã bị thu hồi"] ||
        [text containsString:@"has been recalled"]) return;
    __unsafe_unretained id entity = ZUSVaultEntityOfItem(item);
    if (entity) {
        id mt = nil;
        @try { mt = [entity valueForKey:@"mediatype"]; } @catch (NSException *e) {}
        if ([mt isKindOfClass:[NSNumber class]] && [mt intValue] != 0) return;
    }
    NSString *dkey = [@"id:" stringByAppendingString:mid];
    ZUSVaultSync(^{
        id before = ZUSReadObject(ZUS_KEY_VAULT);
        BOOL presentBefore = NO;
        if ([before isKindOfClass:[NSArray class]]) {
            for (id e in (NSArray *)before) {
                if ([e isKindOfClass:[NSDictionary class]] && [e[@"dkey"] isEqualToString:dkey]) { presentBefore = YES; break; }
            }
        }
        if (presentBefore) return;
        ZUSVaultCaptureImpl(item);
        id after = ZUSReadObject(ZUS_KEY_VAULT);
        if ([after isKindOfClass:[NSArray class]] && [(NSArray *)after count]) {
            id head = [(NSArray *)after firstObject];
            if ([head isKindOfClass:[NSDictionary class]] && [head[@"dkey"] isEqualToString:dkey]) {
                ZUSLog(@"kho thu hồi: đã cất 1 tin đi (cất sớm qua cửa hiển thị, khoá id:%@)", mid);
            }
        }
    });
}

static void (*gOutgoingOrigDisplay)(id, SEL, id, BOOL) = NULL;
static void ZUSOutgoingDisplay(id rcv, SEL _cmd, id item, BOOL retry) {
    if (gOutgoingOrigDisplay) gOutgoingOrigDisplay(rcv, _cmd, item, retry);
    @try { ZUSOutgoingStashTry(item); } @catch (NSException *e) {}
}

static void ZUSInstallOutgoingStash(void) {
    static BOOL started = NO;
    if (started) return;
    Class cell = NSClassFromString(@"ALChatTableItemCell");
    if (!cell) { ZUSLog(@"cất sớm tin đi: không có class ALChatTableItemCell — chưa gắn móc"); return; }
    SEL sel = NSSelectorFromString(@"displayTalkTableItem:shouldRetryDownload:");
    Method m = class_getInstanceMethod(cell, sel);
    if (!m) { ZUSLog(@"cất sớm tin đi: ALChatTableItemCell không có displayTalkTableItem:shouldRetryDownload: — chưa gắn móc"); return; }
    BOOL ok = ((int)method_getNumberOfArguments(m) == 4);
    if (ok) { char *t = method_copyArgumentType(m, 2); ok = (t && t[0] == '@'); if (t) free(t); }
    if (ok) { char *t = method_copyArgumentType(m, 3); ok = (t && t[0] == 'B'); if (t) free(t); }
    if (!ok) {
        ZUSLog(@"cất sớm tin đi: displayTalkTableItem:shouldRetryDownload: có chữ ký lạ (enc %s) — bỏ qua cho an toàn", method_getTypeEncoding(m) ?: "?");
        return;
    }
    started = YES;
    MSHookMessageEx(cell, sel, (IMP)ZUSOutgoingDisplay, (IMP *)&gOutgoingOrigDisplay);
    ZUSLog(@"cất sớm tin đi: đã gắn móc hiển thị ô chat ALChatTableItemCell.displayTalkTableItem: (cất sớm tin chữ vào kho thu hồi)");
}

// 1.4.23: cầu nối parser cho dump sâu của kho — móc chung
// (ZUSGenericHook) khi chặn một cửa thu hồi có tham số đầu là đối
// tượng parser thì cất cặp (item → parser) vào đây; ZUSVaultCapture
// lấy ra dùng ngay trong cùng lượt gọi (đồng bộ, không giữ lâu).
// Quá 16 cặp chưa dùng thì xoá hết cho an toàn.
static NSMutableDictionary *gVaultParsers = nil;

static void ZUSVaultStashParser(__unsafe_unretained id item, __unsafe_unretained id parser) {
    if (!item || !parser) return;
    // 1.4.47: ghi từ điển parser đi cùng CHỈ trên
    // hàng đợi nối tiếp của kho — đây là đúng
    // dòng setObject:forKeyedSubscript: trong
    // ngăn xếp văng 17:54:20 khi hai luồng phụ
    // cùng cất một lúc.
    ZUSVaultSync(^{
        if (!gVaultParsers) gVaultParsers = [NSMutableDictionary dictionary];
        if (gVaultParsers.count > 16) [gVaultParsers removeAllObjects];
        gVaultParsers[[NSValue valueWithPointer:(__bridge void *)item]] = parser;
    });
}

static id ZUSVaultTakeParser(__unsafe_unretained id item) {
    if (!item) return nil;
    __block id p = nil;
    // 1.4.47: lấy + rút cặp parser cũng qua hàng
    // đợi của kho (đang ở trên hàng đợi — vd từ
    // trong thân cất tin — thì chạy thẳng nhờ
    // khoá specific, không kẹt).
    ZUSVaultSync(^{
        if (!gVaultParsers) return;
        NSValue *k = [NSValue valueWithPointer:(__bridge void *)item];
        p = gVaultParsers[k];
        if (p) [gVaultParsers removeObjectForKey:k];
    });
    return p;
}

// ----- 1.4.51 (a)+(b)+(c): TẮT GHI CHÚ THU
// HỒI + PHÁP CHỨNG TÍN HIỆU THU HỒI THẬT +
// SĂN KHUNG BONG BÓNG TRONG Ô CHAT -----
// Log máy thật 1.4.50 (phiên 20:02:19,
// 2026-12-06): chặn + giữ nguyên CHẠY ĐÚNG
// (không tin nào mất) nhưng TÍN HIỆU ĐÁNH
// DẤU SAI — "đã đánh dấu tin" nổ 12 lần,
// 8 lần dồn trong đúng 1 giây (20:03:10)
// cùng 16 dòng chặn thu hồi và 14 lần cất
// kho: cửa updateUndoWithParser: chạy qua
// MỌI tin mỗi lần nạp/đồng bộ đoạn chat
// (cả phiên 124 lần chặn) nên "một lần
// chặn" không phân biệt nổi thu hồi thật
// với nạp thường — tin thường cũng bị
// đánh dấu rồi mang ghi chú. Ghi chú lại
// neo ở dải trên contentView của ô (x=12)
// nên lệch vị trí (tin đi bong bóng nằm
// bên phải). Bản này:
// (a) TẮT khâu đánh dấu + ghi chú: gỡ lời
// gọi đánh dấu khỏi ZUSNoteBlocked (hàm
// trở về nguyên dạng 1.4.49 — quyết định
// chặn không đổi một dòng), không lắp móc
// ghi chú nữa, lần chạy đầu của 1.4.51
// XOÁ tập bền "recalledKept" để dấu cũ
// không bao giờ gắn được; toàn bộ helper
// đánh dấu/gắn của 1.4.50 bị GỠ BỎ — chỉ
// giữ khoá tập (cho khâu xoá) và chuỗi
// trích mã tin (pháp chứng dùng lại).
// (b) PHÁP CHỨNG TÍN HIỆU (chỉ ghi log):
// tại đúng điểm chặn updateUndoWithParser:
// — nơi cả item lẫn parser đều có mặt và
// tham số parser đã được kiểm chứng từ
// 1.4.24 — 40 lần chặn đầu của phiên in
// một dòng dấu vân tay: lớp item + mã tin
// + lớp parser + giá trị các trường ứng
// viên đọc phòng thủ từ CẢ item lẫn
// parser; đối chiếu một lần thu hồi THẬT
// (có ghi giờ) với các lần nạp thường sẽ
// lộ trường phân biệt. Kèm rà soát một
// lần mỗi phiên: liệt kê mọi hàm chứa
// recall/undo/revoke trên các lớp dữ
// liệu chat đã biết (bảng trắng) — chỉ
// ghi log, KHÔNG lắp móc lên cửa nào.
// (c) SĂN BONG BÓNG (chỉ ghi log): móc
// hiển thị ô chat ALChatTableItemCell.
// displayTalkTableItem:shouldRetryDownload:
// giữ nguyên mẫu kiểm chữ ký "@B" của
// 1.4.50 nhưng thân móc CHỈ gọi gốc rồi
// dump cây con của 3 ô đầu mỗi phiên —
// vòng sau neo ghi chú theo khung bong
// bóng thật tìm được.
static NSString * const kZUSRecalledKeptKey = @"recalledKept";

// Bóc mã tin của một item — CHUỖI TRÍCH Y HỆT
// khâu cất kho trong ZUSVaultCaptureImpl (mã
// này chính là phần sau "id:" của khoá kho).
// 1.4.50 viết cho khâu đánh dấu; 1.4.51 giữ
// nguyên thân hàm cho pháp chứng in mã tin
// của lần chặn — khâu cất kho không đụng
// vào chuỗi trích này.
static NSString *ZUSRecallItemMessageID(__unsafe_unretained id item) {
    if (!item) return nil;
    static NSArray *idKeys = nil;
    if (!idKeys) idKeys = @[@"messageId", @"msgId", @"globalId", @"globalMsgId", @"msgGlobalId", @"clientId", @"messageID", @"id"];
    NSString *mid = nil;
    for (NSString *k in idKeys) {
        id v = nil;
        @try { v = [item valueForKey:k]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]] && [v length]) { mid = v; break; }
        if ([v isKindOfClass:[NSNumber class]]) { mid = [v stringValue]; break; }
    }
    __unsafe_unretained id entity = nil;
    if (!mid.length) {
        entity = ZUSVaultEntityOfItem(item);
        if (entity) {
            id v = nil;
            @try { v = [entity valueForKey:@"messageId"]; } @catch (NSException *e) {}
            if ([v isKindOfClass:[NSString class]] && [v length]) mid = v;
            else if ([v isKindOfClass:[NSNumber class]]) mid = [v stringValue];
        }
    }
    if (!mid.length && entity) mid = ZUSVaultEntityID(entity);
    return mid;
}

// (a) Lần chạy đầu của 1.4.51: XOÁ tập bền
// "recalledKept" tích từ 1.4.50 — ghi chú
// đã tắt thì dấu cũ còn sót trong kho
// prefs cũng phải sạch, không để vòng sau
// nào vô tình gắn lại. Ghi qua hàng đợi
// nối tiếp của kho (kỷ luật 1.4.47) như
// khâu ghi dấu cũ; tập không có thì thôi.
static void ZUSRecallKeptClearOnce(void) {
    ZUSVaultSync(^{
        id old = ZUSReadObject(kZUSRecalledKeptKey);
        if ([old isKindOfClass:[NSArray class]] && [(NSArray *)old count]) {
            ZUSWriteSharedValue(kZUSRecalledKeptKey, @[]);
            ZUSLog(@"chống thu hồi: đã xoá dấu cũ (tắt ghi chú ở 1.4.51) — %lu mã tích từ 1.4.50", (unsigned long)[(NSArray *)old count]);
        } else if (old) {
            ZUSWriteSharedValue(kZUSRecalledKeptKey, @[]);
        }
    });
}

// ----- (b) PHÁP CHỨNG TÍN HIỆU THU HỒI -----
// Tên trường ứng viên: chứa một trong các
// mảnh undo/recall/revoke/delete/state/
// status/type/action/msgType (không phân
// biệt hoa thường — "type" đã bao "msgType"
// nhưng cứ liệt kê đủ như bản chốt).
static BOOL ZUSRecallFieldNameMatches(NSString *lowerName) {
    static NSArray *keys = nil;
    if (!keys) keys = @[@"undo", @"recall", @"revoke", @"delete", @"state", @"status", @"type", @"action", @"msgtype"];
    for (NSString *k in keys) if ([lowerName containsString:k]) return YES;
    return NO;
}

// Giá trị in được của một trường: chỉ chữ
// (cắt 40 ký tự) và số (BOOL đi qua KVC
// cũng thành NSNumber) — object lạ thì bỏ
// qua, không in, không giữ.
static NSString *ZUSRecallForensicValue(__unsafe_unretained id v) {
    if (!v) return nil;
    if ([v isKindOfClass:[NSString class]]) {
        NSString *s = (NSString *)v;
        if (!s.length) return @"''";
        return [NSString stringWithFormat:@"'%@'", s.length > 40 ? [[s substringToIndex:40] stringByAppendingString:@"…"] : s];
    }
    if ([v isKindOfClass:[NSNumber class]]) return [(NSNumber *)v stringValue];
    return nil;
}

// Thu giá trị các trường ứng viên của một
// đối tượng: thuộc tính + ivar của lớp lá
// và tối đa 3 tầng lớp cha, đọc bằng
// valueForKey: trong @try/@catch (mẫu
// phòng thủ của các dump kho sẵn có), tối
// đa 24 trường để dòng log không phình.
static NSString *ZUSRecallForensicFields(__unsafe_unretained id obj) {
    if (!obj) return @"";
    NSMutableArray *parts = [NSMutableArray array];
    Class c = object_getClass(obj);
    int depth = 0;
    while (c && depth < 4 && parts.count < 24) {
        unsigned pc = 0;
        objc_property_t *pl = class_copyPropertyList(c, &pc);
        for (unsigned i = 0; i < pc && parts.count < 24; i++) {
            NSString *pn = @(property_getName(pl[i]));
            if (!ZUSRecallFieldNameMatches([pn lowercaseString])) continue;
            id v = nil;
            @try { v = [obj valueForKey:pn]; } @catch (NSException *e) {}
            NSString *s = ZUSRecallForensicValue(v);
            if (s) [parts addObject:[NSString stringWithFormat:@"%@=%@", pn, s]];
        }
        if (pl) free(pl);
        unsigned ic = 0;
        Ivar *il = class_copyIvarList(c, &ic);
        for (unsigned i = 0; i < ic && parts.count < 24; i++) {
            NSString *nm = @(ivar_getName(il[i]));
            NSString *bare = [nm hasPrefix:@"_"] ? [nm substringFromIndex:1] : nm;
            if (!ZUSRecallFieldNameMatches([bare lowercaseString])) continue;
            id v = nil;
            @try { v = [obj valueForKey:bare]; } @catch (NSException *e) {}
            NSString *s = ZUSRecallForensicValue(v);
            if (s) [parts addObject:[NSString stringWithFormat:@"%@=%@", nm, s]];
        }
        if (il) free(il);
        c = class_getSuperclass(c);
        depth++;
    }
    return [parts componentsJoinedByString:@", "];
}

// DẤU VÂN TAY một lần chặn thu hồi: gọi từ
// đúng điểm chặn updateUndoWithParser:
// trong móc chung (cùng chỗ khâu cất
// parser — tham số parser đã kiểm chứng
// là đối tượng thật từ 1.4.24), CHỈ GHI
// LOG, tối đa 40 lần đầu mỗi phiên; quyết
// định chặn và luồng chạy không đổi.
static void ZUSRecallForensic(__unsafe_unretained id item, __unsafe_unretained id parser) {
    static int fpCount = 0;
    if (fpCount++ >= 40) return;
    NSString *mid = ZUSRecallItemMessageID(item);
    NSString *fi = ZUSRecallForensicFields(item);
    NSString *fp = ZUSRecallForensicFields(parser);
    ZUSLog(@"pháp chứng thu hồi: %@ id=%@ parser=%@ {item: %@} {parser: %@}",
           NSStringFromClass(object_getClass(item)), mid.length ? mid : @"?",
           parser ? NSStringFromClass(object_getClass(parser)) : @"?", fi, fp);
}

// Rà soát cửa ứng viên thu hồi: khai báo
// trước (định nghĩa ngay sau bảng trắng —
// nơi có sẵn danh sách các lớp dữ liệu
// chat đã biết), chỉ ghi log, không lắp
// móc lên bất kỳ cửa nào.
static void ZUSRecallForensicCensus(void);

// ----- (c) SĂN KHUNG BONG BÓNG -----
// Dump cây con của một ô chat: duyệt bằng
// ngăn xếp tường minh (không đệ quy, không
// block tự gọi), sâu ≤ 6, tối đa 120 dòng;
// mỗi dòng: lớp + khung + bo góc của lớp
// (đọc thẳng thuộc tính layer — luôn đọc
// được trên view sống).
static void ZUSBubbleDumpCell(__unsafe_unretained id cellObj, int idx) {
    if (![cellObj isKindOfClass:[UIView class]]) return;
    UIView *root = (UIView *)cellObj;
    ZUSLog(@"pháp chứng bong bóng: ô #%d lớp %@ — cây con (lớp + khung + bo góc):", idx, NSStringFromClass([root class]));
    NSMutableArray *stack = [NSMutableArray array];
    [stack addObject:@[root, @0]];
    int lines = 0;
    while (stack.count && lines < 120) {
        NSArray *top = [stack lastObject];
        [stack removeLastObject];
        UIView *v = (UIView *)top[0];
        int depth = [top[1] intValue];
        CGRect f = v.frame;
        NSMutableString *indent = [NSMutableString string];
        for (int i = 0; i < depth; i++) [indent appendString:@"  "];
        ZUSLog(@"pháp chứng bong bóng: %@%@ {{%.1f, %.1f}, {%.1f, %.1f}} bo=%.1f", indent, NSStringFromClass([v class]), f.origin.x, f.origin.y, f.size.width, f.size.height, v.layer.cornerRadius);
        lines++;
        if (depth < 6) {
            NSArray *subs = v.subviews;
            for (NSInteger i = (NSInteger)subs.count - 1; i >= 0; i--) [stack addObject:@[subs[i], @(depth + 1)]];
        }
    }
}

// Móc hiển thị ô chat BẢN PHÁP CHỨNG: cùng
// cửa và cùng mẫu kiểm chữ ký với móc ghi
// chú của 1.4.50 (và móc hiển thị của lớp
// viết-lại — các móc xâu chuỗi qua orig),
// nhưng thân móc CHỈ gọi gốc nguyên vẹn
// rồi dump 3 ô đầu mỗi phiên. Không thêm
// view nào, không đổi hành vi nào.
static void (*gBubbleOrigDisplay)(id, SEL, id, BOOL) = NULL;
static void ZUSBubbleDisplay(id rcv, SEL _cmd, id item, BOOL retry) {
    if (gBubbleOrigDisplay) gBubbleOrigDisplay(rcv, _cmd, item, retry);
    static int dumpCount = 0;
    if (dumpCount < 3) {
        int idx = ++dumpCount;
        @try { ZUSBubbleDumpCell(rcv, idx); } @catch (NSException *e) {}
    }
}

static void ZUSInstallBubbleHunt(void) {
    static BOOL started = NO;
    if (started) return;
    Class cell = NSClassFromString(@"ALChatTableItemCell");
    if (!cell) { ZUSLog(@"pháp chứng bong bóng: không có class ALChatTableItemCell — chưa gắn móc săn"); return; }
    SEL sel = NSSelectorFromString(@"displayTalkTableItem:shouldRetryDownload:");
    Method m = class_getInstanceMethod(cell, sel);
    if (!m) { ZUSLog(@"pháp chứng bong bóng: ALChatTableItemCell không có displayTalkTableItem:shouldRetryDownload: — chưa gắn móc săn"); return; }
    BOOL ok = ((int)method_getNumberOfArguments(m) == 4);
    if (ok) { char *t = method_copyArgumentType(m, 2); ok = (t && t[0] == '@'); if (t) free(t); }
    if (ok) { char *t = method_copyArgumentType(m, 3); ok = (t && t[0] == 'B'); if (t) free(t); }
    if (!ok) {
        ZUSLog(@"pháp chứng bong bóng: displayTalkTableItem:shouldRetryDownload: có chữ ký lạ (enc %s) — bỏ qua cho an toàn", method_getTypeEncoding(m) ?: "?");
        return;
    }
    started = YES;
    MSHookMessageEx(cell, sel, (IMP)ZUSBubbleDisplay, (IMP *)&gBubbleOrigDisplay);
    ZUSLog(@"pháp chứng bong bóng: đã gắn móc hiển thị ô chat ALChatTableItemCell.displayTalkTableItem: (chỉ ghi log — dump 3 ô đầu)");
}

static void ZUSNoteBlocked(id self, SEL _cmd, int cat) {
    NSString *desc = [NSString stringWithFormat:@"%@.%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    NSString *event = nil;
    // Các hàm bị móc chạy trên nhiều hàng đợi khác nhau (socket, model nhóm...):
    // bộ đếm và sự kiện gần nhất phải cập nhật trong khoá, tránh hai luồng cùng ghi.
    @synchronized (gOrigs) {
        if (cat == 1) { gBlockedRead++; gLastEvent = [NSString stringWithFormat:@"chặn đã-xem: %@", desc]; }
        else if (cat == 2) { gBlockedTyping++; gLastEvent = [NSString stringWithFormat:@"chặn đang-nhập: %@", desc]; }
        else if (cat == 3) { gBlockedDelivered++; gLastEvent = [NSString stringWithFormat:@"chặn đã-nhận: %@", desc]; }
        else { gBlockedRecall++; gLastEvent = [NSString stringWithFormat:@"chặn thu-hồi: %@", desc]; }
        event = gLastEvent;
    }
    // 1.3.4 Lite: không ghi log từng lần chặn (bộ đếm + sự kiện gần nhất +
    // chẩn đoán vẫn ghi như thường) — bớt hẳn hàng nghìn lần mở/ghi file.
    if (!gLiteMode) ZUSLog(@"ĐÃ CHẶN %@", event);
    if (cat == 4) {
        // 1.3.0 lọc nhiễu kho: chỉ cất khi cửa bị chặn là một *TableItem —
        // nơi nội dung tin còn nằm trên đối tượng. Các cửa ở tầng điều phối
        // (MSDataCoordinator, processor) không mang nội dung tin.
        if ([NSStringFromClass(object_getClass(self)) containsString:@"TableItem"]) ZUSVaultCapture(self);
    }
    if (gJournal && gZUSCurrentThreadID.length) {
        @synchronized (gJournal) {
            static NSDateFormatter *dayFmt = nil;
            if (!dayFmt) { dayFmt = [[NSDateFormatter alloc] init]; dayFmt.dateFormat = @"yyyy-MM-dd"; }
            NSString *today = [dayFmt stringFromDate:[NSDate date]];
            NSMutableDictionary *entry = [gJournal[gZUSCurrentThreadID] mutableCopy];
            if (!entry || ![entry[@"day"] isEqualToString:today])
                entry = [@{@"name": gZUSCurrentThreadName ?: @"", @"day": today, @"seen": @0, @"typing": @0, @"delivered": @0, @"recall": @0} mutableCopy];
            NSString *k = ZUSCatKey(cat);
            if (k.length) entry[k] = @([entry[k] intValue] + 1);
            if (gZUSCurrentThreadName.length) entry[@"name"] = gZUSCurrentThreadName;
            gJournal[gZUSCurrentThreadID] = entry;
        }
    }
    ZUSWriteDiagThrottled();
}

// Nhóm của một cửa có đang bật hay không (1.1.0: 4 nhóm).
static BOOL ZUSActiveForCat(int cat) {
    if (!gEnabled) return NO;
    if (!gLicensed) return NO;
    if (cat != 4 && !ZUSScheduleActiveNow()) return NO;
    switch (cat) {
        case 1: return gUnseen;
        case 2: return gHideTyping;
        case 3: return gHideDelivered;
        case 4: return gAntiRecall;
        default: return NO;
    }
}

// Riêng nhóm đã-nhận: tắt công tắc đã-nhận thì các lần gọi THUẦN đã-nhận được
// đi qua, nhưng lần gọi nào mang cờ isSeen=YES (tham số thứ hai của cả 5 cửa
// delivered) vẫn bị chặn theo nhóm đã-xem — chống lọt đã-xem qua cửa hậu.
static BOOL ZUSActiveDelivered(BOOL isSeen) {
    if (!gEnabled) return NO;
    if (!gLicensed) return NO;
    if (!ZUSScheduleActiveNow()) return NO;
    if (gHideDelivered) return YES;
    return gUnseen && isSeen;
}


// Lịch giờ (anh yêu cầu: mặc định TẮT, không đặt sẵn — chỉ khi anh chủ
// động bật và đặt khung giờ mới có tác dụng). Ngoài khung giờ: các nhóm
// chặn 1–3 nằm im như tắt; chống thu hồi (nhóm 4) không bị lịch chi phối.
static BOOL ZUSScheduleActiveNow(void) {
    if (!gSchedEnabled) return YES;
    NSDateComponents *c = [[NSCalendar currentCalendar] components:(NSCalendarUnitHour | NSCalendarUnitMinute) fromDate:[NSDate date]];
    int cur = (int)(c.hour * 60 + c.minute);
    if (gSchedFrom == gSchedTo) return YES;
    if (gSchedFrom < gSchedTo) return cur >= gSchedFrom && cur < gSchedTo;
    return cur >= gSchedFrom || cur < gSchedTo;
}

// Cửa thuộc tầng màn hình chat hay không — cài riêng theo đoạn chat chỉ áp
// ở tầng này (đúng đoạn đang mở); tầng socket/dữ liệu luôn theo cài chung.
static BOOL ZUSIsChatLayer(NSString *cn) {
    if (!cn) return NO;
    return [cn isEqualToString:@"BaseChatTVC"] || [cn isEqualToString:@"BaseChatProcessor"] ||
           [cn isEqualToString:@"ConversationModel"] || [cn isEqualToString:@"GroupConversationModel"] ||
           [cn containsString:@"ChatViewController"] || [cn containsString:@"ChatTVC"];
}

static NSString *ZUSCatKey(int cat) {
    switch (cat) {
        case 1: return @"seen";
        case 2: return @"typing";
        case 3: return @"delivered";
        case 4: return @"recall";
        default: return @"";
    }
}

// Quyết định chặn cho một lần gọi cụ thể: có cài riêng cho đoạn chat đang
// mở (Bật=luôn chặn / Tắt=luôn cho qua ở tầng màn hình chat) thì theo cài
// riêng; không có thì theo đường chung như cũ. Công tắc tổng vẫn là cổng
// trên cùng. Nhóm đã-nhận chạy ở tầng socket nên luôn theo cài chung.
static BOOL ZUSActiveForCall(int cat, __unsafe_unretained id self) {
    if ((cat == 1 || cat == 2 || cat == 4) && gZUSCurrentThreadID.length &&
        ZUSIsChatLayer(NSStringFromClass(object_getClass(self)))) {
        NSDictionary *per = gPerChat[gZUSCurrentThreadID];
        id v = per ? per[ZUSCatKey(cat)] : nil;
        if ([v isKindOfClass:[NSNumber class]]) {
            if (!gEnabled) return NO;
            return [v intValue] == 1;
        }
    }
    return ZUSActiveForCat(cat);
}

static NSString *ZUSCatLabel(int cat) {
    switch (cat) {
        case 1: return @"đã-xem";
        case 2: return @"đang-nhập";
        case 3: return @"đã-nhận";
        case 4: return @"thu-hồi";
        default: return @"?";
    }
}

// 1.4.60 (a): khai báo trước hàm giữ tin ở
// cửa parser của lớp viết-lại (định nghĩa ở
// vùng viết-lại phía dưới, ngay trước khâu
// hiển thị cơ chế C) — móc chung dưới đây
// gọi nó NGAY SAU khi nhả cửa parser tin
// chữ cho gốc chạy xong.
static void ZUSRewriteParserDoorRestore(id item);

// Hàm thay thế chung cho các hàm tối đa 2 tham số: bật tính năng thì chặn
// (không chạy gốc, trả 0), tắt thì chạy gốc và trả NGUYÊN giá trị gốc.
// Từ 1.0.6 mọi hàm thay thế trả long long: hàm đích trả số nguyên/BOOL/con trỏ
// đều về qua x0 nên giữ nguyên bit; hàm trả void thì nơi gọi bỏ qua x0.
// QUAN TRỌNG (gốc vụ văng 1.0.4): tham số PHẢI khai __unsafe_unretained.
// Khai `id` thường thì ARC coi chúng là strong và tự chèn objc_retain cho từng
// tham số ngay khi vào hàm — hàm đích nào có tham số là số nguyên (không phải
// object) sẽ bị retain như một địa chỉ bộ nhớ và sập ngay tại cửa, trước khi
// kịp chặn hay ghi log (đã chứng minh ở mức lệnh máy từ file .ips của 1.0.4).
static long long ZUSGenericHook(__unsafe_unretained id self, SEL _cmd, __unsafe_unretained id a1, __unsafe_unretained id a2) {
    void *orig = NULL; int cat = 0; NSString *key = nil;
    ZUSFindOrigCat(self, _cmd, &orig, &cat, &key);
    ZUSNoteCalledOnce(self, _cmd, key);
    // Cờ isSeen nằm ở byte thấp của thanh ghi tham số thứ hai. PHẢI vòng qua
    // void* trước khi ép sang số nguyên: bít-mặt-nạ trực tiếp trên con trỏ id
    // là lỗi cứng -Wdeprecated-objc-pointer-introspection trên SDK mới nhất
    // (build đầu của ZUS 1.1.0 chết đúng dòng này). Dưới ARC, phép ép id ->
    // void* bắt buộc ghi (__bridge void*) — ép trần (void*) cũng là lỗi cứng.
    void *a2Raw = (__bridge void *)a2;
    BOOL active = (cat == 3) ? ZUSActiveDelivered(((uintptr_t)a2Raw & 0xFF) != 0) : ZUSActiveForCall(cat, self);
    // 1.4.56 (a) CƠ CHẾ B — NHẢ CỬA PARSER TIN CHỮ:
    // đúng MỘT cửa — updateUndoWithParser: trên đúng
    // lớp tin chữ MessageTableItem (so ĐÚNG lớp, không
    // gồm lớp con — hẹp nhất có thể) — không còn bị
    // chặn khi cơ chế B đang bật (gRewriteRecall; cổng
    // active ở trên đã gồm công tắc chính + chống thu
    // hồi). Khâu cất parser, pháp chứng và khâu cất
    // kho chạy y như ở đường chặn (cất TRƯỚC khi cho
    // qua — đúng ba việc ZUSNoteBlocked + hai dòng
    // trên nó vẫn làm cho cửa này, trừ việc chặn):
    // chỉ khác là KHÔNG ghi "ĐÃ CHẶN", không đếm chặn
    // (ở đây không có gì bị chặn) rồi gọi gốc để Zalo
    // áp thu hồi THẬT vào dữ liệu của nó. Mọi cửa thu
    // hồi khác (Photo/File/Video và các lớp còn lại)
    // và mọi cửa khác giữ nguyên quyết định chặn.
    if (active && gRewriteRecall && cat == 4 && sel_isEqual(_cmd, @selector(updateUndoWithParser:))) {
        static Class zusBMsgItemCls = nil;
        if (!zusBMsgItemCls) zusBMsgItemCls = NSClassFromString(@"MessageTableItem");
        if (zusBMsgItemCls && object_getClass(self) == zusBMsgItemCls) {
            ZUSVaultStashParser(self, a1);
            ZUSRecallForensic(self, a1);
            ZUSVaultCapture(self);
            static BOOL zusBDoorLogged = NO;
            if (!zusBDoorLogged) {
                zusBDoorLogged = YES;
                ZUSLog(@"chống thu hồi B: đã nhả cửa parser tin chữ MessageTableItem.updateUndoWithParser:");
            }
            long long zusBRet = 0;
            if (orig) zusBRet = ((long long (*)(__unsafe_unretained id, SEL, __unsafe_unretained id, __unsafe_unretained id))orig)(self, _cmd, a1, a2);
            // 1.4.60 (a): GIỮ TIN Ở CỬA PARSER —
            // gốc đã áp trạng thái thu hồi lên
            // item xong thì giữ tin NGAY TẠI
            // ĐÂY (hàm ở vùng viết-lại): mọi
            // lần Zalo dựng lại tin (thu hồi
            // trực tiếp lẫn nạp từ dữ liệu khi
            // mở app) đều đi qua cửa này, nên
            // bản sao được áp lại mỗi lần dựng
            // — đúng điểm mù của 1.4.59 (giữ ở
            // cửa viết-lại xong bị lượt dựng
            // lại từ dữ liệu đè mất, khâu hiển
            // thị im lặng). Chuỗi cất/pháp
            // chứng/cất kho TRƯỚC gốc ở trên
            // không đổi một dòng.
            ZUSRewriteParserDoorRestore(self);
            return zusBRet;
        }
    }
    if (active) {
        // 1.4.24: CHỈ cất parser ở đúng cửa updateUndoWithParser:
        // (mã hoá v24@0:8@16 — 1 tham số đối tượng, parser thật).
        // TUYỆT ĐỐI không cất ở các cửa thu hồi khác:
        // ChatEntity.preprocessMessageUndo là cửa 0 THAM SỐ
        // (v16@0:8) — a1 ở đó là rác thanh ghi, không phải đối
        // tượng. Bản 1.4.23 cất rác đó vào từ điển, từ điển gửi
        // retain vào địa chỉ rác làm Zalo văng EXC_BAD_ACCESS
        // ~7 giây sau mỗi lần mở (bằng chứng: .ips 2026-12-02
        // 13:20, ngăn xếp ZUS → setObject:forKeyedSubscript: →
        // objc_msgSend; log 2 phiên đều dừng ngay sau dòng "lần
        // đầu được gọi: ChatGroupEntity.preprocessMessageUndo"
        // mà không có dòng ĐÃ CHẶN theo sau). Bài học gốc 1.0.4:
        // tham số của móc chung có thể là số thô/rác — chỉ được
        // đụng vào khi mã hoá của cửa chứng minh đó là đối tượng.
        if (cat == 4 && sel_isEqual(_cmd, @selector(updateUndoWithParser:))) ZUSVaultStashParser(self, a1);
        // 1.4.51 (b): pháp chứng tín hiệu thu hồi — CHỈ GHI LOG ở
        // đúng điểm chặn này (40 lần đầu mỗi phiên), quyết định
        // chặn và khâu cất kho không đổi.
        if (cat == 4 && sel_isEqual(_cmd, @selector(updateUndoWithParser:))) ZUSRecallForensic(self, a1);
        ZUSNoteBlocked(self, _cmd, cat);
        return 0;
    }
    if (orig) return ((long long (*)(__unsafe_unretained id, SEL, __unsafe_unretained id, __unsafe_unretained id))orig)(self, _cmd, a1, a2);
    return 0;
}

// 1.4.57 (a): khai báo trước bộ phân loại media của
// lớp viết-lại (định nghĩa ở vùng viết-lại phía dưới) —
// khâu nhả cửa ghi DB trong ZUSHook5 ngay dưới dùng
// ĐÚNG bộ phân loại này trên entity, như cửa viết-lại.
static BOOL ZUSRewriteIsMediaEntity(id entity);

// 1.4.59 (a): khai báo trước thêm ba hàm của
// lớp viết-lại (định nghĩa ở vùng viết-lại
// phía dưới) — nhánh nhả cửa ghi DB trong
// ZUSHook5 ngay dưới dùng chúng để cất kho
// + ghi sổ theo mã thu hồi THẬT.
static BOOL ZUSRewriteTextIdValid(NSString *mid);
static void ZUSRewriteStoreOriginal(NSString *mid, NSString *text);
static void ZUSRewriteRecordTextId(NSString *mid);

// 1.4.59 (a): SỔ PHÁN QUYẾT CHUYỂN TAY —
// cửa viết-lại (ZUSRewriteUpdateUndo) đăng
// ký phán quyết chữ/media của MỖI lần thu
// hồi vào sổ này, khoá bằng con trỏ entity;
// cửa ghi DB (trong ZUSHook5) tra sổ TRƯỚC
// khi tự phân loại. Lý do: cửa viết-lại
// phân loại entity ở trạng thái TRƯỚC thu
// hồi (đáng tin — cùng bộ phân loại vẫn
// dùng ở đó), còn cửa ghi DB chạy SAU khi
// lệnh thu hồi đã áp dụng nên entity đã bị
// biến đổi — log ZUS16 của 1.4.58 chốt cửa
// ghi DB tự phân loại ra "entity là media"
// cho đúng sự kiện mà cửa viết-lại báo
// media=0 (tin chữ) và giữ chặn oan. Sổ
// nhỏ: tối đa 64 mục, cũ nhất bị đẩy ra
// (FIFO); cửa ghi DB tra trúng là LẤY RA
// luôn (mỗi phán quyết dùng đúng một lần).
// Mọi lần chạm vào sổ đều qua
// @synchronized trên khoá riêng tạo bằng
// dispatch_once — cùng khuôn khoá của sổ
// mã đã xử lý ở 1.4.47 (bài học đồng bộ
// luồng của kho thu hồi: các cửa thu hồi
// chạy trên luồng xử lý tin của Zalo,
// không phải luồng chính).
static NSMutableDictionary *gZUSPendingVerdicts = nil;
static NSMutableArray *gZUSPendingOrder = nil;
static NSObject *ZUSPendingLock(void) {
    static NSObject *lock = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ lock = [[NSObject alloc] init]; });
    return lock;
}
static void ZUSRewritePendingSet(id entity, BOOL isMedia, NSString *original) {
    if (!entity) return;
    NSValue *key = [NSValue valueWithPointer:(__bridge void *)entity];
    NSMutableDictionary *entry = [NSMutableDictionary dictionary];
    entry[@"media"] = @(isMedia);
    if (original.length) entry[@"original"] = original;
    @synchronized (ZUSPendingLock()) {
        if (!gZUSPendingVerdicts) {
            gZUSPendingVerdicts = [NSMutableDictionary dictionary];
            gZUSPendingOrder = [NSMutableArray array];
        }
        if (![gZUSPendingVerdicts objectForKey:key]) {
            [gZUSPendingOrder addObject:key];
            while (gZUSPendingOrder.count > 64) {
                NSValue *oldKey = gZUSPendingOrder[0];
                [gZUSPendingOrder removeObjectAtIndex:0];
                [gZUSPendingVerdicts removeObjectForKey:oldKey];
            }
        }
        gZUSPendingVerdicts[key] = entry;
    }
}
static NSDictionary *ZUSRewritePendingTake(id entity) {
    if (!entity) return nil;
    NSValue *key = [NSValue valueWithPointer:(__bridge void *)entity];
    NSDictionary *entry = nil;
    @synchronized (ZUSPendingLock()) {
        entry = gZUSPendingVerdicts[key];
        if (entry) {
            [gZUSPendingVerdicts removeObjectForKey:key];
            [gZUSPendingOrder removeObject:key];
        }
    }
    return entry;
}

// Hàm thay thế cho các hàm 5 tham số nguyên/con trỏ (sendStatusTyping trả về Q;
// từ 1.0.6 thêm cửa lớp dữ liệu 5 tham số thuộc nhóm đã-xem — điều kiện kích
// hoạt phải xét cả hai nhóm như các hàm thay thế khác, nếu chỉ xét nhóm
// đang-nhập như trước đây thì cửa đã-xem 5 tham số sẽ không bao giờ bị chặn).
static long long ZUSHook5(__unsafe_unretained id self, SEL _cmd, void *a1, void *a2, void *a3, void *a4, void *a5) {
    void *orig = NULL; int cat = 0; NSString *key = nil;
    ZUSFindOrigCat(self, _cmd, &orig, &cat, &key);
    ZUSNoteCalledOnce(self, _cmd, key);
    BOOL active = ZUSActiveForCall(cat, self);
    // 1.4.58 (a) CƠ CHẾ C — NHẢ CỬA GHI DB THU HỒI
    // TIN CHỮ (viết lại nhánh nhả của 1.4.57 — đúng
    // MỘT cửa: updateDBUndoWithChatEntity:undo-
    // GlobalId:undoClientId:fromSrc:completion:
    // của UndoChatProcessor). CHẨN ĐOÁN ĐIỂM CHẾT
    // CỦA 1.4.57 (từ code + log ZUS15): cửa này do
    // CHÍNH ZUSHook5 này phục vụ — bảng trắng ghi
    // argc=5 và bộ phân phối lắp móc chọn ZUSHook5
    // cho argc==5; log lắp móc trên máy thật xác
    // nhận đã móc (enc=v56@0:8@16q24q32q40@?48).
    // Ở phiên 1.4.57 (07:02) cổng ngoài CHẮC CHẮN
    // đã qua: cửa vẫn bị chặn qua đúng nhánh
    // "if (active) ZUSNoteBlocked" ở cuối hàm này
    // (muốn chặn được thì active phải bật), và
    // khâu nhả cửa parser — cùng cổng active +
    // gRewriteRecall, cùng phiên — đã chạy lúc
    // 07:02:23. Vậy nhánh nhả của 1.4.57 chết ở
    // MỘT TRONG HAI chốt trong KHÔNG có dòng log
    // nào: (1) phép so con trỏ self == (id)
    // NSClassFromString(@"UndoChatProcessor"),
    // hoặc (2) nhánh entity (tham số 1 rỗng / bộ
    // phân loại ZUSRewriteIsMediaEntity trả
    // media / lỗi bị @catch nuốt im lặng). Bản
    // này: khớp lớp nhận theo ĐÚNG bản chất HÀM
    // CLASS — self là chính đối tượng Class, khớp
    // khi con trỏ bằng HOẶC tên lớp bằng (miễn
    // nhiễm chuyện đăng ký lớp); giữ nguyên cổng
    // (active + gRewriteRecall) và phân loại
    // media/chữ bằng ĐÚNG bộ phân loại của cửa
    // viết-lại trên entity tham số 1 (tham số 2–4
    // là số nguyên — TUYỆT ĐỐI không đụng như đối
    // tượng, bài học #54; tham số 5 là block hoàn
    // tất, chuyển nguyên vẹn); và ĐÁNH GIÁ + GHI
    // LOG MỘT LẦN mỗi phiên với kết quả + lý do
    // để log máy thật sau kết án được đúng chốt.
    // Media hoặc không phân loại được → giữ chặn
    // như cũ. Mọi cửa 5 tham số khác giữ nguyên.
    // 1.4.59 (a): thêm ĐƯỜNG CHUYỂN TAY lên
    // trước đường tự phân loại này — cửa
    // viết-lại đăng ký phán quyết theo con
    // trỏ entity (xem sổ phán quyết ngay
    // phía trên ZUSHook5), cửa này tra sổ
    // trước: trúng phán quyết thì theo phán
    // quyết, trượt mới tự phân loại như
    // 1.4.58 (log đánh giá ghi rõ đi đường
    // nào). Nguyên nhân: log ZUS16 của
    // 1.4.58 — đường tự phân loại ở đây đọc
    // entity SAU khi thu hồi đã áp dụng nên
    // kết luận "entity là media" cho đúng
    // sự kiện cửa viết-lại báo tin chữ và
    // giữ chặn oan; phán quyết của cửa
    // viết-lại lấy ở trạng thái TRƯỚC thu
    // hồi mới là phán quyết đáng tin.
    if (cat == 4 &&
        sel_isEqual(_cmd, @selector(updateDBUndoWithChatEntity:undoGlobalId:undoClientId:fromSrc:completion:))) {
        BOOL zusPHandled = NO;
        NSDictionary *zusPVerdict = ZUSRewritePendingTake((__bridge id)a1);
        if (zusPVerdict) {
            // Trúng phán quyết: MEDIA hoặc cổng
            // đang tắt → giữ chặn như cũ (rơi
            // xuống nhánh chặn chung cuối hàm)
            // và KHÔNG tự phân loại nữa.
            zusPHandled = YES;
            if (![zusPVerdict[@"media"] boolValue] && active && gRewriteRecall) {
                static BOOL zusPHitLogged = NO;
                if (!zusPHitLogged) {
                    zusPHitLogged = YES;
                    ZUSLog(@"chống thu hồi C: cửa ghi DB — đã đánh giá (kết quả=nhả, lý do=phán quyết chuyển tay từ cửa thu hồi)");
                }
                // Cất bản sao + ghi sổ huy hiệu
                // theo mã thu hồi THẬT: tham số 2
                // (undoGlobalId) là số nguyên q
                // theo mã hoá đã kiểm chứng ở
                // 1.4.57 — đọc như số nguyên,
                // TUYỆT ĐỐI không đụng như đối
                // tượng (bài học #54).
                long long zusPGid = (long long)(intptr_t)a2;
                long long zusPCid = (long long)(intptr_t)a3;
                NSString *zusPOriginal = zusPVerdict[@"original"];
                // 1.4.60 (a): ghi sổ theo CẢ HAI
                // mã số của cửa (tham số 2 và 3,
                // đều là số nguyên q theo mã hoá
                // đã kiểm chứng — đọc như số
                // nguyên, TUYỆT ĐỐI không đụng
                // như đối tượng): log ZUS17 của
                // 1.4.59 chốt tham số mang tên
                // undoGlobalId hoá ra chứa mã
                // client (1796608490417) trong
                // khi mã toàn cục thật của tin
                // là 8569610641155 — ghi cả hai
                // mã qua chốt hợp lệ 1.4.55 thì
                // mọi chuỗi tra cứu đều khớp.
                NSMutableArray *zusPRecIds = [NSMutableArray array];
                long long zusPIds[2] = { zusPGid, zusPCid };
                for (int zusPI = 0; zusPI < 2; zusPI++) {
                    NSString *zusPIdStr = [NSString stringWithFormat:@"%lld", zusPIds[zusPI]];
                    if (!ZUSRewriteTextIdValid(zusPIdStr)) continue;
                    if (zusPOriginal.length) ZUSRewriteStoreOriginal(zusPIdStr, zusPOriginal);
                    ZUSRewriteRecordTextId(zusPIdStr);
                    if (![zusPRecIds containsObject:zusPIdStr]) [zusPRecIds addObject:zusPIdStr];
                }
                NSString *zusPIdsLog = nil;
                if (zusPRecIds.count) zusPIdsLog = [zusPRecIds componentsJoinedByString:@", "];
                else zusPIdsLog = [NSString stringWithFormat:@"%lld", zusPGid];
                static int zusPRelLogged = 0;
                if (zusPRelLogged++ < 5) ZUSLog(@"chống thu hồi C: cửa ghi DB — đã nhả theo phán quyết cửa thu hồi (id=%@)", zusPIdsLog);
                if (orig) return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4, a5);
                return 0;
            }
        }
        if (!zusPHandled) {
        static Class zusCDBCls = nil;
        if (!zusCDBCls) zusCDBCls = NSClassFromString(@"UndoChatProcessor");
        BOOL zusCDBGate = (active && gRewriteRecall);
        BOOL zusCDBClsOK = NO;
        NSString *zusCDBRcvName = nil;
        if (class_isMetaClass(object_getClass(self))) {
            zusCDBRcvName = NSStringFromClass((Class)self);
            zusCDBClsOK = (zusCDBCls && self == (id)zusCDBCls) || [zusCDBRcvName isEqualToString:@"UndoChatProcessor"];
        }
        BOOL zusCDBEntNil = (a1 == NULL);
        BOOL zusCDBClassified = NO;
        BOOL zusCDBMedia = NO;
        if (!zusCDBEntNil) {
            @try {
                zusCDBMedia = ZUSRewriteIsMediaEntity((__bridge id)a1);
                zusCDBClassified = YES;
            } @catch (NSException *e) {}
        }
        BOOL zusCDBRelease = (zusCDBGate && zusCDBClsOK && zusCDBClassified && !zusCDBMedia);
        static BOOL zusCDBEvalLogged = NO;
        if (!zusCDBEvalLogged) {
            zusCDBEvalLogged = YES;
            NSString *zusCDBReason = nil;
            if (zusCDBRelease) zusCDBReason = @"đủ điều kiện: cổng bật, đúng lớp UndoChatProcessor, entity là tin chữ";
            else if (!zusCDBGate) zusCDBReason = @"cổng chưa bật (active hoặc công tắc viết-lại)";
            else if (!zusCDBClsOK) zusCDBReason = [NSString stringWithFormat:@"lớp nhận không khớp (nhận=%@)", zusCDBRcvName ?: @"(không phải đối tượng lớp)"];
            else if (zusCDBEntNil) zusCDBReason = @"entity (tham số 1) rỗng";
            else if (!zusCDBClassified) zusCDBReason = @"không phân loại được entity";
            else zusCDBReason = @"entity là media — giữ chặn";
            ZUSLog(@"chống thu hồi C: cửa ghi DB — đã đánh giá (kết quả=%@, lý do=%@ (đường: tự phân loại — không có phán quyết chuyển tay))", zusCDBRelease ? @"nhả" : @"chặn", zusCDBReason);
        }
        if (zusCDBRelease) {
            static int zusCDBRelLogged = 0;
            if (zusCDBRelLogged++ < 5) ZUSLog(@"chống thu hồi B: đã nhả cửa ghi DB thu hồi tin chữ UndoChatProcessor.updateDBUndoWithChatEntity:");
            if (orig) return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4, a5);
            return 0;
        }
        } // hết khối !zusPHandled (1.4.59 (a): đường tự phân loại 1.4.58 — chỉ chạy khi trượt phán quyết chuyển tay)
    }
    if (active) { ZUSNoteBlocked(self, _cmd, cat); return 0; }
    if (orig) return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4, a5);
    return 0;
}

// Hàm thay thế cho các hàm 3 tham số nguyên/con trỏ (cùng nguyên tắc thanh ghi).
static long long ZUSHook3(__unsafe_unretained id self, SEL _cmd, void *a1, void *a2, void *a3) {
    void *orig = NULL; int cat = 0; NSString *key = nil;
    ZUSFindOrigCat(self, _cmd, &orig, &cat, &key);
    ZUSNoteCalledOnce(self, _cmd, key);
    BOOL active = (cat == 3) ? ZUSActiveDelivered(((uintptr_t)a2 & 0xFF) != 0) : ZUSActiveForCall(cat, self);
    if (active) { ZUSNoteBlocked(self, _cmd, cat); return 0; }
    if (orig) return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *))orig)(self, _cmd, a1, a2, a3);
    return 0;
}

// Hàm thay thế cho các hàm 4 tham số nguyên/con trỏ (gửi đang nhập ở ChatDataManager).
static long long ZUSHook4(__unsafe_unretained id self, SEL _cmd, void *a1, void *a2, void *a3, void *a4) {
    void *orig = NULL; int cat = 0; NSString *key = nil;
    ZUSFindOrigCat(self, _cmd, &orig, &cat, &key);
    ZUSNoteCalledOnce(self, _cmd, key);
    BOOL active = ZUSActiveForCall(cat, self);
    if (active) { ZUSNoteBlocked(self, _cmd, cat); return 0; }
    if (orig) return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4);
    return 0;
}

// Hàm thay thế cho các hàm 6 tham số nguyên/con trỏ (mới ở 1.0.6, cho cửa lớp
// dữ liệu InboxDataManager.processUpdateStatusInboxEntityThreadId:msgType:
// newStatus:seenTime:updateUI:updateDB:). 6 tham số thật vẫn nằm trọn trong
// thanh ghi x2–x7; từ 7 tham số trở lên tham số tràn xuống ngăn xếp nên KHÔNG
// dùng mẫu này — đó là lý do cửa 7 tham số của InboxDataManager tạm chưa móc.
static long long ZUSHook6(__unsafe_unretained id self, SEL _cmd, void *a1, void *a2, void *a3, void *a4, void *a5, void *a6) {
    void *orig = NULL; int cat = 0; NSString *key = nil;
    ZUSFindOrigCat(self, _cmd, &orig, &cat, &key);
    ZUSNoteCalledOnce(self, _cmd, key);
    BOOL active = ZUSActiveForCall(cat, self);
    if (active) { ZUSNoteBlocked(self, _cmd, cat); return 0; }
    if (orig) return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4, a5, a6);
    return 0;
}

// ---------------- Danh sách trắng (log máy thật 1.0.3 + điểm móc ZaloTools đã kiểm chứng) ----------------
// cat: 1 = đã-xem, 2 = đang-nhập. argc = số tham số thật kỳ vọng (không tính self/_cmd).
typedef struct {
    const char *cls;
    const char *sel;
    int cat;
    int argc;
} ZUSEntry;

static const ZUSEntry kZUSWhitelist[] = {
    // Lớp màn hình chat: điểm phát sinh "đã xem" khi mở đoạn chat
    { "BaseChatTVC", "sendSeenInfoInboxEntity:", 1, 1 },
    { "BaseChatTVC", "sendSeenForLastReadMessage", 1, 0 },
    { "BaseChatTVC", "sendSeenMessageWithChatEntity:", 1, 1 },
    { "BaseChatTVC", "sendSeenMessageWithTalkTableItem:", 1, 1 },
    // Lớp xử lý chat
    { "BaseChatProcessor", "sendSeenMessages:messageDict:incomingData:", 1, 3 },
    // Lớp quản lý hàng đợi + gửi "đã xem" lên máy chủ
    { "ChatSendSeenDataManager", "sendSeenWithChatEntity:", 1, 1 },
    { "ChatSendSeenDataManager", "addChatSeenWithLastChatEntity:", 1, 1 },
    { "ChatSendSeenDataManager", "_sendSeenMessageWithSeenData:messageType:", 1, 2 },
    { "ChatSendSeenDataManager", "sendSeenLastMessageWithThreadIds:withMessageType:", 1, 2 },
    { "ChatSendSeenDataManager", "sendSeenServer", 1, 0 },
    { "ChatSendSeenDataManager", "forceSendSeenServer", 1, 0 },
    { "ChatSendSeenDataManager", "sendSeenServerPeriodicallyIfNeeded", 1, 0 },
    { "ChatSendSeenDataManager", "sendAllFailedSeenMessage", 1, 0 },
    // Lớp socket: xác nhận đã nhận/đã xem đi thẳng ra đường truyền
    { "ChatSocketCmdHelper", "sendSeenChatACK:withSubCommandType:", 1, 2 },
    { "ChatSocketCmdHelper", "sendSeenGroupChatACKByData:withSubCommandType:", 1, 2 },
    { "ChatSocketCmdHelper", "sendSingleChatDeliveredMessages:isSeen:", 3, 2 },
    { "ChatSocketCmdHelper", "sendE2eeSingleChatDeliveredMessages:isSeen:", 3, 2 },
    { "ChatSocketCmdHelper", "sendGroupChatDeliveredMessages:isSeen:", 3, 2 },
    { "ChatSocketCmdHelper", "sendE2eeGroupChatDeliveredMessages:isSeen:", 3, 2 },
    { "ChatSocketCmdHelper", "sendChatDeliveredMessages:isSeen:commandType:", 3, 3 },
    // Lớp cập nhật trạng thái đã xem ngay trong máy (giữ chữ đậm trong danh sách chat)
    { "ConversationModel", "updateLastSeenWithMessage:type:", 1, 2 },
    { "ConversationModel", "_updateLastSeenWithMessage:type:", 1, 2 },
    { "ConversationModel", "updateLocalLastSeenMessageWithDelay", 1, 0 },
    { "ConversationModel", "clearMentionAndUpdateLastSeenWithDelay:", 1, 1 },
    { "ConversationModel", "setLastSeenObject:", 1, 1 },
    // Story: cập nhật trạng thái đã xem Story (tên hàm trong chính bản Zalo
    // của máy, log 1.0.3) — đi theo nhóm đã-xem.
    { "StoryManager", "updateSeenStoryStatus:", 1, 1 },
    { "StoryEntity", "updateSeen:", 1, 1 },
    // Lớp dữ liệu: ghi trạng thái đã xem thẳng vào giao diện + cơ sở dữ liệu —
    // đường rò mà log 1.0.5 đã chứng minh (cả 25 cửa trên đều chặn mà chữ vẫn
    // mất đậm). Tên hàm lấy từ danh sách ứng viên trong chính bản Zalo của máy
    // (log 1.0.3). Cửa InboxDataManager 7 tham số (processUpdateStatusInbox-
    // EntityForThreadId:globalId:clientId:messageType:newStatus:updateUI:
    // updateDB:) tạm chưa móc — xem ghi chú ở ZUSHook6.
    { "ChatDataManager", "processUpdateStatusChatSeenChatGroup:withNewStatusSeen:withUI:withDB:", 1, 4 },
    { "ChatDataFlow", "processUpdateStatusSeenChatGroup:withNewStatusSeen:withUI:withDB:", 1, 4 },
    { "InboxDataManager", "processUpdateStatusInboxEntityThreadId:msgType:withNewStatus:withUI:withDB:", 1, 5 },
    { "InboxDataManager", "processUpdateStatusInboxEntityThreadId:msgType:newStatus:seenTime:updateUI:updateDB:", 1, 6 },
    { "InboxDataManager", "processDecreaseUnreadOfThread:withType:shouldUpdateDB:shouldUpdateUI:", 1, 4 },
    { "ChatProcessor", "processResetUnreadWithSeenData:msgType:withCompletion:", 1, 3 },
    { "ChatProcessor", "processResetUnreadOfThread:msgType:msgMarker:", 1, 3 },
    { "ChatDataManager", "updateMaxSeenGlobalId:withMessageType:withCompletion:", 1, 3 },
    { "ChatDataManager", "checkSendClearUnreadType:withInboxEntity:messageType:withToUserId:", 1, 4 },
    // Chống thu hồi: chuỗi xử lý "undo" của Zalo — điểm móc lấy từ dylib của
    // ZaloTools (BVN) nhắm đúng thế hệ Zalo này (ký hiệu Logos trong dylib ghi
    // đủ class + selector + số tham số; hai mục ChatUIManager và một mục
    // UndoChatProcessor là HÀM CLASS, bộ lắp móc tự nhận diện qua metaclass).
    { "MSDataCoordinator", "handleRecallMessageNotification:", 4, 1 },
    { "MSDataCoordinator", "_handleRecallWithData:", 4, 1 },
    { "UndoChatProcessor", "updateDBUndoWithChatEntity:undoGlobalId:undoClientId:fromSrc:completion:", 4, 5 },
    { "ChatUIManager", "processUndoWithSocketChatEntity:", 4, 1 },
    { "ChatUIManager", "handleUpdateUndoWithChatEntity:fromSrc:shouldDeleteMsg:shouldRemovePage:completion:", 4, 5 },
    { "ChatEntity", "preprocessMessageUndo", 4, 0 },
    { "TalkTableItem", "updateUndoWithParser:", 4, 1 },
    // Lớp gửi "đang nhập..."
    { "ChatDataManager", "sendTypingWithType:toUserId:messageType:isE2eeChat:", 2, 4 },
    { "ChatSocketCmdHelper", "sendStatusTyping:withCommand:withSubCommand:withDestType:withGlobalMessageId:", 2, 5 },
};
static const unsigned kZUSWhitelistCount = sizeof(kZUSWhitelist) / sizeof(kZUSWhitelist[0]);

// 1.4.51 (b): rà soát cửa ứng viên thu hồi — CHỈ GHI LOG,
// một lần mỗi phiên: liệt kê mọi hàm chứa recall/undo/
// revoke (không phân biệt hoa thường) trên các lớp dữ
// liệu chat ĐÃ BIẾT trong bảng trắng ở trên (cùng tập lớp
// các vòng dò cửa trước vẫn dùng), in dạng
// "pháp chứng thu hồi: cửa ứng viên <lớp> <hàm>". Không
// lắp móc lên bất kỳ cửa nào — vòng này chỉ lập bản đồ
// để vòng sau chọn đúng cửa tín hiệu thu hồi thật.
static void ZUSRecallForensicCensus(void) {
    static BOOL done = NO;
    if (done) return;
    done = YES;
    NSMutableArray *names = [NSMutableArray array];
    for (unsigned i = 0; i < kZUSWhitelistCount; i++) {
        NSString *n = @(kZUSWhitelist[i].cls);
        if (![names containsObject:n]) [names addObject:n];
    }
    int logged = 0;
    for (NSString *n in names) {
        Class c = NSClassFromString(n);
        if (!c) continue;
        for (int meta = 0; meta < 2; meta++) {
            Class t = meta ? object_getClass(c) : c;
            unsigned mc = 0;
            Method *ml = class_copyMethodList(t, &mc);
            for (unsigned j = 0; j < mc && logged < 200; j++) {
                NSString *sn = NSStringFromSelector(method_getName(ml[j]));
                NSString *sl = [sn lowercaseString];
                if ([sl containsString:@"recall"] || [sl containsString:@"undo"] || [sl containsString:@"revoke"]) {
                    if (meta) ZUSLog(@"pháp chứng thu hồi: cửa ứng viên %@ (class) %@", n, sn);
                    else ZUSLog(@"pháp chứng thu hồi: cửa ứng viên %@ %@", n, sn);
                    logged++;
                }
            }
            if (ml) free(ml);
        }
    }
    ZUSLog(@"pháp chứng thu hồi: rà soát cửa ứng viên xong — %d cửa trên %lu lớp đã biết", logged, (unsigned long)names.count);
}

static long gHookedTotal = 0;

// ===== Cửa seenTime: móc RIÊNG đúng kiểu (1.1.3 bổ sung) =====
// InboxDataManager.processUpdateStatus…seenTime:… có tham số double nên bộ
// móc chung bị cổng an toàn từ chối ở mọi bản trước — hàm thay thế khai
// ĐÚNG chữ ký gốc (double đi qua nguyên vẹn khi chuyển tiếp).
// 1.4.4 — THẢ CỬA NÀY (anh chốt 2026-11-27 sau khi bằng chứng chốt
// hạ): quy tắc cũ "nhóm đã-xem bật + seenTime > 0 thì chặn" hoá ra
// chặn đúng cập nhật ĐÃ NHẬN của tin MÌNH GỬI. Log 1.4.3 + ảnh hai
// đầu của anh chứng minh tới từng giây: mỗi lần anh gửi tin (cửa
// Inbox ghi status=2 cho qua) thì 1–4 giây sau cửa này được gọi với
// status=3 và seenTime BẰNG ĐÚNG mốc giờ của tin vừa gửi (21:40:47→
// seenTime 21:40:46, 21:40:55→21:40:55, 21:41:11→21:41:11,
// 21:42:19→21:42:19) — bản cũ CHẶN tất cả nên máy anh kẹt "Đã gửi"
// trong khi PC hiện "Đã nhận". Nghĩa đúng của tham số: seenTime ở
// cửa này là MỐC GIỜ CỦA TIN ĐƯỢC CẬP NHẬT TRẠNG THÁI và status=3
// là ĐÃ NHẬN — không phải "ai đó đã xem lúc nào" như tên gọi gợi ý
// (cách đọc cũ từ 1.1.3 là sai). Cửa này chỉ ÁP trạng thái vào hồ sơ
// cục bộ (updateUI/updateDB trên máy anh), không gửi gì ra ngoài:
// phía tin ĐẾN, bên kia biết anh đã nhận/đã xem hay không là do các
// cửa BÁO CÁO (send…DeliveredMessages, sendSeen…, addChatSeen…)
// quyết định — các cửa đó vẫn chặn nguyên; độ đậm chưa-đọc do cửa
// giảm số chưa đọc giữ. Từ 1.4.4: cho qua 100%, chỉ ghi bằng chứng
// (40 lần gọi đầu + mọi lần status>=3, trần 300/phiên) để vòng kiểm
// chứng hai đầu đối chiếu.
typedef void (*ZUSSeenTimeIMP)(__unsafe_unretained id, SEL, __unsafe_unretained id, long long, unsigned long long, double, BOOL, BOOL);
static ZUSSeenTimeIMP gZUSOrigSeenTime = NULL;
static int gZUSSeenTimeCalls = 0;
static int gZUSSeenTimeHigh = 0;
static BOOL gZUSSeenTimeHighFull = NO;

static void ZUSSeenTimeHook(__unsafe_unretained id self, SEL _cmd, __unsafe_unretained id threadId, long long msgType, unsigned long long newStatus, double seenTime, BOOL updateUI, BOOL updateDB) {
    // 1.4.4: KHÔNG chặn nữa — cho qua nguyên vẹn 100% (xem ghi chú
    // trên đầu mục), chỉ ghi bằng chứng như cửa Inbox ở 1.4.2.
    if (gZUSSeenTimeCalls < 40) {
        gZUSSeenTimeCalls++;
        ZUSLog(@"cửa seenTime gọi lần %d: status=%llu seenTime=%.0f UI=%d DB=%d -> cho qua (1.4.4: không chặn nữa)", gZUSSeenTimeCalls, newStatus, seenTime, updateUI, updateDB);
    }
    if (newStatus >= 3) {
        if (gZUSSeenTimeHigh < 300) {
            gZUSSeenTimeHigh++;
            ZUSLog(@"cửa seenTime [status>=3 #%d]: thread=%@ status=%llu seenTime=%.0f UI=%d DB=%d -> cho qua (1.4.4)", gZUSSeenTimeHigh, threadId, newStatus, seenTime, updateUI, updateDB);
        } else if (!gZUSSeenTimeHighFull) {
            gZUSSeenTimeHighFull = YES;
            ZUSLog(@"cửa seenTime: đã đủ 300 dòng bằng chứng status>=3 — ngừng ghi tới hết phiên");
        }
    }
    if (gZUSOrigSeenTime) gZUSOrigSeenTime(self, _cmd, threadId, msgType, newStatus, seenTime, updateUI, updateDB);
}

static void ZUSInstallSeenTimeHook(Class cls, Method m, BOOL isClass) {
    if (gZUSOrigSeenTime) return;
    SEL sel = method_getName(m);
    Class target = isClass ? object_getClass(cls) : cls;
    void *orig = NULL;
    MSHookMessageEx(target, sel, (IMP)ZUSSeenTimeHook, (IMP *)&orig);
    if (!orig) {
        ZUSLog(@"móc HỎNG: %@ %@", NSStringFromClass(cls), NSStringFromSelector(sel));
        return;
    }
    gZUSOrigSeenTime = (ZUSSeenTimeIMP)orig;
    gHookedTotal++;
    ZUSLog(@"đã móc [đã-xem] %@.%@ enc=%s (móc riêng đúng kiểu — có tham số double; 1.4.4 — KHÔNG chặn nữa, chỉ ghi bằng chứng)", NSStringFromClass(cls), NSStringFromSelector(sel), method_getTypeEncoding(m));
}

// ===== Cửa trạng thái Inbox 5 tham số: móc RIÊNG theo newStatus (1.3.4) =====
// InboxDataManager.processUpdateStatusInboxEntityThreadId:msgType:
// withNewStatus:withUI:withDB: — enc máy thật v48@0:8@16q24Q32B40B44.
// Trước 1.3.4 cửa này đi qua hàm thay thế chung ZUSHook5: nhóm đã-xem bật là
// CHẶN MỌI lần gọi, không nhìn newStatus. Cập nhật trạng thái tin MÌNH GỬI
// (Đang gửi → Đã gửi/Đã nhận) đi qua đúng cửa này nên bị nuốt cả UI lẫn DB:
// tin tới tay người nhận mà máy mình kẹt chữ "Đang gửi" tới khi bên kia đọc
// (anh chứng minh 2026-11-27: nhiều máy, Wi-Fi lẫn 5G, gỡ tweak hoặc
// vnodebypass là hết). 1.3.4 móc riêng theo mẫu cửa seenTime: chỉ chặn khi
// newStatus == 3 (giá trị đã-xem MƯỢN từ log của cửa seenTime — cùng họ,
// cùng class, mọi lần gọi đều status=3 kèm seenTime>0).
// 1.4.2 — anh chốt làm CẢ HAI phương án A + B (2026-11-27): máy anh báo
// tin mình gửi dừng ở "Đã gửi", không bao giờ lên "Đã nhận" — triệu chứng
// khớp 1:1 với việc 3 ở ĐÚNG cửa này là ĐÃ NHẬN chứ không phải đã-xem
// (thang giá trị mượn từ cửa seenTime là sai cho cửa này; log máy anh
// trước giờ chỉ bắt được status=2 cho qua, chưa từng có status=3 nào của
// cửa này để đối chiếu trực tiếp). (A) Từ bản này cửa này KHÔNG CHẶN bất
// kỳ trạng thái nào nữa — cho qua nguyên vẹn 100%, tin mình gửi hiện đủ
// Đang gửi → Đã nhận → Đã xem; quyền riêng tư phía tin ĐẾN vẫn do các
// cửa mạng + cửa seenTime gánh (không đụng). (B) Đồng thời ghi bằng
// chứng riêng cho đúng cửa này: 40 lần gọi đầu (mọi status) + mọi lần
// status>=3 (trần 300/phiên) kèm threadId/msgType/UI/DB — vòng sau nếu
// cần chặn lại thì chặn theo bằng chứng của CHÍNH cửa này. Đánh đổi đã
// nói rõ với anh: cửa này phục vụ cả 2 chiều mà tham số không có cờ
// chiều, nên phía tin đến, người gửi CÓ THỂ thấy "đã nhận" ngay khi tin
// tới máy mình (trước khi mình mở chat) — chờ bài test 2 chiều của anh.
typedef void (*ZUSInboxStatusIMP)(__unsafe_unretained id, SEL, __unsafe_unretained id, long long, unsigned long long, BOOL, BOOL);
static ZUSInboxStatusIMP gZUSOrigInboxStatus = NULL;
static int gZUSInboxStatusCalls = 0;
static int gZUSInboxStatusHigh = 0;
static BOOL gZUSInboxStatusHighFull = NO;

static void ZUSInboxStatusHook(__unsafe_unretained id self, SEL _cmd, __unsafe_unretained id threadId, long long msgType, unsigned long long newStatus, BOOL withUI, BOOL withDB) {
    if (gZUSInboxStatusCalls < 40) {
        gZUSInboxStatusCalls++;
        ZUSLog(@"cửa trạng thái Inbox gọi lần %d: thread=%@ msgType=%lld newStatus=%llu UI=%d DB=%d -> cho qua (A)", gZUSInboxStatusCalls, threadId, msgType, newStatus, withUI, withDB);
    }
    if (newStatus >= 3) {
        if (gZUSInboxStatusHigh < 300) {
            gZUSInboxStatusHigh++;
            ZUSLog(@"cửa trạng thái Inbox [status>=3 #%d]: thread=%@ msgType=%lld newStatus=%llu UI=%d DB=%d -> cho qua (A), ghi bằng chứng (B)", gZUSInboxStatusHigh, threadId, msgType, newStatus, withUI, withDB);
        } else if (!gZUSInboxStatusHighFull) {
            gZUSInboxStatusHighFull = YES;
            ZUSLog(@"cửa trạng thái Inbox: đã ghi đủ 300 dòng status>=3 — ngừng ghi chi tiết tới hết phiên");
        }
    }
    if (gZUSOrigInboxStatus) gZUSOrigInboxStatus(self, _cmd, threadId, msgType, newStatus, withUI, withDB);
}

static void ZUSInstallInboxStatusHook(Class cls, Method m, BOOL isClass) {
    if (gZUSOrigInboxStatus) return;
    SEL sel = method_getName(m);
    Class target = isClass ? object_getClass(cls) : cls;
    void *orig = NULL;
    MSHookMessageEx(target, sel, (IMP)ZUSInboxStatusHook, (IMP *)&orig);
    if (!orig) {
        ZUSLog(@"móc HỎNG: %@ %@", NSStringFromClass(cls), NSStringFromSelector(sel));
        return;
    }
    gZUSOrigInboxStatus = (ZUSInboxStatusIMP)orig;
    gHookedTotal++;
    ZUSLog(@"đã móc [đã-xem] %@.%@ enc=%s (móc riêng 1.3.4; 1.4.2 — KHÔNG chặn nữa (A), chỉ ghi bằng chứng status>=3 (B))", NSStringFromClass(cls), NSStringFromSelector(sel), method_getTypeEncoding(m));
}

// ---------------- Lắp móc theo danh sách ----------------

static void ZUSInstallHook(Class cls, Method m, BOOL isClass, int cat, IMP repl) {
    SEL sel = method_getName(m);
    NSString *key = ZUSKeyFor(cls, sel, isClass);
    @synchronized (gOrigs) { if (gOrigs[key]) return; }
    Class target = isClass ? object_getClass(cls) : cls;
    void *orig = NULL;
    MSHookMessageEx(target, sel, repl, (IMP *)&orig);
    if (!orig) {
        ZUSLog(@"móc HỎNG: %@ %@", NSStringFromClass(cls), NSStringFromSelector(sel));
        return;
    }
    @synchronized (gOrigs) {
        gOrigs[key] = [NSValue valueWithPointer:orig];
        gCats[key] = @(cat);
    }
    gHookedTotal++;
    ZUSLog(@"đã móc [%@] %@.%@ enc=%s", ZUSCatLabel(cat), NSStringFromClass(cls), NSStringFromSelector(sel), method_getTypeEncoding(m));
}

static void ZUSInstallWhitelist(void) {
    for (unsigned i = 0; i < kZUSWhitelistCount; i++) {
        const ZUSEntry *e = &kZUSWhitelist[i];
        Class cls = objc_getClass(e->cls);
        if (!cls) {
            ZUSLog(@"chưa thấy class %s (mục %s)", e->cls, e->sel);
            continue;
        }
        SEL sel = sel_registerName(e->sel);
        Method m = class_getInstanceMethod(cls, sel);
        BOOL isClass = NO;
        if (!m) { m = class_getClassMethod(cls, sel); isClass = YES; }
        if (!m) {
            ZUSLog(@"không thấy hàm %s.%s", e->cls, e->sel);
            continue;
        }
        if ((int)method_getNumberOfArguments(m) - 2 != e->argc) {
            ZUSLog(@"bỏ qua (số tham số khác kỳ vọng): %s.%s", e->cls, e->sel);
            continue;
        }
        if (e->argc == 6 && strcmp(e->cls, "InboxDataManager") == 0 &&
            strcmp(e->sel, "processUpdateStatusInboxEntityThreadId:msgType:newStatus:seenTime:updateUI:updateDB:") == 0) {
            ZUSInstallSeenTimeHook(cls, m, isClass);
            continue;
        }
        // 1.3.4: cửa trạng thái Inbox 5 tham số cũng móc riêng — xem
        // ZUSInboxStatusHook (1.4.2: không chặn nữa (A) + ghi bằng chứng
        // status>=3 (B)). Mục vẫn nằm nguyên trong danh sách trắng nên
        // tổng 45 cửa không đổi.
        if (e->argc == 5 && strcmp(e->cls, "InboxDataManager") == 0 &&
            strcmp(e->sel, "processUpdateStatusInboxEntityThreadId:msgType:withNewStatus:withUI:withDB:") == 0) {
            ZUSInstallInboxStatusHook(cls, m, isClass);
            continue;
        }
        BOOL safe; IMP repl;
        if (e->argc <= 2)      { safe = ZUSEncodingIsSafe(m);        repl = (IMP)ZUSGenericHook; }
        else if (e->argc == 3) { safe = ZUSEncodingIsSafeN(m, 3);    repl = (IMP)ZUSHook3; }
        else if (e->argc == 4) { safe = ZUSEncodingIsSafeN(m, 4);    repl = (IMP)ZUSHook4; }
        else if (e->argc == 5) { safe = ZUSEncodingIsSafeN(m, 5);    repl = (IMP)ZUSHook5; }
        else                   { safe = ZUSEncodingIsSafeN(m, 6);    repl = (IMP)ZUSHook6; }
        if (!safe) {
            ZUSLog(@"bỏ qua (kiểu dữ liệu không an toàn): %s.%s enc=%s", e->cls, e->sel, method_getTypeEncoding(m));
            continue;
        }
        ZUSInstallHook(cls, m, isClass, e->cat, repl);
    }
    ZUSLog(@"danh sách trắng: %u mục, đã móc tổng %ld", kZUSWhitelistCount, gHookedTotal);
    ZUSWriteSharedValue(ZUS_DIAG_CANDIDATES, @(kZUSWhitelistCount));
    ZUSWriteSharedValue(ZUS_DIAG_HOOKED, @(gHookedTotal));
    ZUSWriteSharedValue(ZUS_DIAG_SKIPPED, @((long)kZUSWhitelistCount - gHookedTotal));
    ZUSWriteSharedValue(ZUS_DIAG_SCAN, [gLogFmt stringFromDate:[NSDate date]]);
    ZUSWriteDiag();
}


// ---------------- Tính năng thêm (1.1.0 chính thức) ----------------
// Toàn bộ phần này tách rời khỏi machinery chặn: mỗi món có công tắc riêng,
// mặc định TẮT (trừ khi ghi chú khác), hỏng thì chỉ hỏng phần đó.

static NSString *ZUSReadString(NSString *key) {
    id fv = ZUSReadFilePrefs()[key];
    if ([fv isKindOfClass:[NSString class]]) return fv;
    CFPropertyListRef v = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)ZUS_DOMAIN);
    if (!v) return nil;
    NSString *r = nil;
    if (CFGetTypeID(v) == CFStringGetTypeID()) r = [(__bridge NSString *)v copy];
    CFRelease(v);
    return r;
}

static NSString *ZUSDocsPath(void) {
    return [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
}

// ----- Tải Story về máy: cho Zalo tự hiện nút lưu của chính nó -----
static BOOL (*gOrigStoryCanDownload)(__unsafe_unretained id, SEL) = NULL;
static BOOL gStoryInstalled = NO;

static BOOL ZUSStoryCanDownload(__unsafe_unretained id self, SEL _cmd) {
    if (gEnabled && gStoryDownload) return YES;
    if (gOrigStoryCanDownload) return gOrigStoryCanDownload(self, _cmd);
    return NO;
}

static void ZUSInstallStoryDownload(void) {
    if (gStoryInstalled) return;
    SEL sel = sel_registerName("isAllowDownloadCurrentStory");
    NSArray *cands = @[@"UXStoryMediaViewController", @"UXStoryMediaPage", @"UXStoryMediaObject"];
    for (NSString *name in cands) {
        Class cls = objc_getClass(name.UTF8String);
        if (!cls) continue;
        Method m = class_getInstanceMethod(cls, sel);
        if (!m) continue;
        if (!ZUSEncodingIsSafe(m)) { ZUSLog(@"tải Story: bỏ qua %@ (kiểu dữ liệu không an toàn)", name); continue; }
        MSHookMessageEx(cls, sel, (IMP)ZUSStoryCanDownload, (IMP *)&gOrigStoryCanDownload);
        if (gOrigStoryCanDownload) { gStoryInstalled = YES; ZUSLog(@"đã lắp tính năng tải Story trên %@", name); return; }
    }
    ZUSLog(@"tải Story: không thấy cửa isAllowDownloadCurrentStory trên lớp Story nào");
}

// ----- Màn chắn riêng tư khi rời tiền cảnh -----
static void ZUSShieldSet(BOOL show) {
    dispatch_async(dispatch_get_main_queue(), ^{
        NSSet *scenes = [UIApplication sharedApplication].connectedScenes;
        for (UIScene *scene in scenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            for (UIWindow *w in [(UIWindowScene *)scene windows]) {
                UIView *old = [w viewWithTag:23126];
                if (show) {
                    if (old) { [w bringSubviewToFront:old]; continue; }
                    UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial]];
                    blur.frame = w.bounds;
                    blur.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
                    blur.tag = 23126;
                    [w addSubview:blur];
                } else {
                    [old removeFromSuperview];
                }
            }
        }
    });
}

static void ZUSInstallShieldObservers(void) {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationWillResignActiveNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
        if (gEnabled && gPrivacyShield) ZUSShieldSet(YES);
    }];
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
        ZUSShieldSet(NO);
    }];
}

// ----- Cảnh báo khi Zalo đổi phiên bản -----
static void ZUSCheckZaloVersion(void) {
    NSString *cur = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];
    if (!cur.length) return;
    NSString *last = ZUSReadString(ZUS_KEY_ZALOVER);
    if (last.length && ![last isEqualToString:cur]) {
        ZUSLog(@"Zalo vừa đổi phiên bản: %@ -> %@ — nếu có tính năng lạ, gửi log để kiểm tra lại cửa móc", last, cur);
        ZUSWriteSharedValue(ZUS_DIAG_ZALOUPD, cur);
        CFPreferencesAppSynchronize((__bridge CFStringRef)ZUS_DOMAIN);
    }
    if (![last isEqualToString:cur]) {
        ZUSWriteSharedValue(ZUS_KEY_ZALOVER, cur);
    }
}

// ----- 1.4.31 F5: tự kiểm tra cập nhật Zalo -----
// Mỗi ngày một lần khi mở Zalo (và ngay khi anh bấm "Kiểm tra
// cập nhật ngay" trong bảng): hỏi App Store qua API tra cứu
// công khai của Apple, so phiên bản với bản Zalo đang cài.
// Có bản mới thì hiện thông báo ngay trong Zalo: "Cập nhật"
// mở trang App Store của Zalo, "Để sau" tắt nhắc cho đúng
// bản đó mãi. Đây là nửa ZALO của tính năng cập nhật — nửa
// ZUS tự cập nhật vẫn để dành như anh dặn.
static BOOL gUpdInFlight = NO;
static BOOL gUpdGateLogged = NO;

static int ZUSVersionCompare(NSString *a, NSString *b) {
    NSArray *pa = [a componentsSeparatedByString:@"."];
    NSArray *pb = [b componentsSeparatedByString:@"."];
    NSUInteger n = MAX(pa.count, pb.count);
    for (NSUInteger i = 0; i < n; i++) {
        int va = i < pa.count ? [pa[i] intValue] : 0;
        int vb = i < pb.count ? [pb[i] intValue] : 0;
        if (va != vb) return va > vb ? 1 : -1;
    }
    return 0;
}

// 1.4.33 FIX-A: Zalo trên máy anh báo phiên bản cài qua
// CFBundleShortVersionString ở DẠNG NÉN "261102.1" (bằng
// chứng: dòng dò gộp in đúng biểu thức đó ra "261102.1",
// còn App Store dùng dạng chấm "26.11.02.1") — so thẳng
// hai dạng thì 261102 > 26 nên bản 1.4.32 kết luận nhầm
// "đã là bản mới nhất" và không hiện thông báo. Hàm này
// nắn dạng nén 6 số + đuôi (YYMMDD.b) về dạng chấm
// (YY.MM.DD.b); dạng chấm sẵn thì giữ nguyên.
static NSString *ZUSVersionDotted(NSString *v) {
    if (!v.length) return v;
    NSArray *parts = [v componentsSeparatedByString:@"."];
    if (parts.count != 2) return v;
    NSString *head = parts[0];
    if (head.length != 6) return v;
    if ([head rangeOfCharacterFromSet:[[NSCharacterSet decimalDigitCharacterSet] invertedSet]].location != NSNotFound) return v;
    return [NSString stringWithFormat:@"%@.%@.%@.%@",
            [head substringToIndex:2],
            [head substringWithRange:NSMakeRange(2, 2)],
            [head substringWithRange:NSMakeRange(4, 2)],
            parts[1]];
}

// 1.4.35: phần HIỆN thông báo tách thành hàm dùng chung
// cho hai đường: (1) kiểm tra mạng thấy bản mới; (2) mở
// Zalo với kết quả đã lưu ở ZUS_KEY_UPDCACHE. Bản cũ để
// mã hiện popup nằm chết trong đường (1) — mốc 24 giờ
// chặn lượt kiểm tra lúc mở máy là popup không bao giờ
// tự hiện (anh phản ánh 2026-12-05: chỉ bấm "Kiểm tra
// cập nhật ngay" trong bảng mới thấy).
static void ZUSUpdatePresentPopup(NSString *storeVer, NSString *relStr, NSString *installed) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if ([UIApplication sharedApplication].applicationState != UIApplicationStateActive) {
            ZUSLog(@"cập nhật: app chưa ở trạng thái active — để lần mở sau nhắc lại");
            return;
        }
        UIViewController *top = ZUSTopVC();
        if (!top || top.presentedViewController) {
            ZUSLog(@"cập nhật: chưa có màn hình trống để hiện thông báo — để lần sau");
            return;
        }
        NSString *msg = [NSString stringWithFormat:@"Phiên bản mới: %@\nPhát hành: %@\nBản của anh: %@", storeVer, relStr, installed];
        UIAlertController *ac = [UIAlertController alertControllerWithTitle:@"Zalo có bản mới" message:msg preferredStyle:UIAlertControllerStyleAlert];
        [ac addAction:[UIAlertAction actionWithTitle:@"Cập nhật" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
            [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"https://apps.apple.com/vn/app/zalo/id579523206"] options:@{} completionHandler:nil];
            ZUSLog(@"cập nhật: anh bấm Cập nhật — mở trang App Store của Zalo %@", storeVer);
        }]];
        [ac addAction:[UIAlertAction actionWithTitle:@"Để sau" style:UIAlertActionStyleCancel handler:^(UIAlertAction *a) {
            ZUSWriteSharedValue(ZUS_KEY_UPDSNOOZE, storeVer);
            ZUSLog(@"cập nhật: anh chọn Để sau — không nhắc lại bản %@", storeVer);
        }]];
        [top presentViewController:ac animated:YES completion:nil];
    });
}

static void ZUSUpdateCheck(BOOL force) {
    if (!gEnabled || !gLicensed || !gUpdCheck) {
        if (!gUpdGateLogged) {
            gUpdGateLogged = YES;
            ZUSLog(@"cập nhật: bỏ qua kiểm tra (bật=%d, bản quyền=%d, công tắc cập nhật=%d)", gEnabled, gLicensed, gUpdCheck);
        }
        return;
    }
    NSTimeInterval now = [[NSDate date] timeIntervalSince1970];
    if (!force) {
        id last = ZUSReadObject(ZUS_KEY_UPDLAST);
        double lastTs = [last isKindOfClass:[NSNumber class]] ? [last doubleValue] : 0;
        if (lastTs > 0 && now - lastTs < 24 * 3600) return;
    }
    if (gUpdInFlight) return;
    gUpdInFlight = YES;
    NSURLRequest *req = [NSURLRequest requestWithURL:[NSURL URLWithString:@"https://itunes.apple.com/lookup?id=579523206"]
                                          cachePolicy:NSURLRequestReloadIgnoringLocalCacheData
                                      timeoutInterval:15];
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        gUpdInFlight = NO;
        NSString *installed = ZUSVersionDotted([[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"]);
        if (err || !data.length) {
            ZUSLog(@"cập nhật: kiểm tra lỗi (%@) — thử lại lần mở sau", err.localizedDescription ?: @"không có dữ liệu");
            return;
        }
        NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
        NSArray *results = [json isKindOfClass:[NSDictionary class]] ? json[@"results"] : nil;
        NSDictionary *first = (results.count && [results[0] isKindOfClass:[NSDictionary class]]) ? results[0] : nil;
        NSString *storeVer = [first[@"version"] isKindOfClass:[NSString class]] ? first[@"version"] : nil;
        NSString *relISO = [first[@"currentVersionReleaseDate"] isKindOfClass:[NSString class]] ? first[@"currentVersionReleaseDate"] : nil;
        if (!storeVer.length || !installed.length) {
            ZUSLog(@"cập nhật: dữ liệu App Store lạ (store=%@, máy=%@) — bỏ qua vòng này", storeVer ?: @"(trống)", installed ?: @"(trống)");
            return;
        }
        // 1.4.33 FIX-A: chỉ đốt lượt 24 giờ SAU khi đã lấy
        // và đọc được dữ liệu thật (cả hai phiên bản đều có
        // và đọc ra số). Lỗi mạng / dữ liệu lạ ở các nhánh
        // trên KHÔNG ghi mốc — lần mở Zalo sau tự kiểm tra
        // lại (bản 1.4.32 ghi mốc trước khi hỏi mạng nên
        // một lần so nhầm là câm luôn cả ngày).
        {
            NSString *svHead = [storeVer componentsSeparatedByString:@"."].firstObject ?: @"";
            NSString *ivHead = [installed componentsSeparatedByString:@"."].firstObject ?: @"";
            NSCharacterSet *nonDigit = [[NSCharacterSet decimalDigitCharacterSet] invertedSet];
            if (!svHead.length || !ivHead.length ||
                [svHead rangeOfCharacterFromSet:nonDigit].location != NSNotFound ||
                [ivHead rangeOfCharacterFromSet:nonDigit].location != NSNotFound) {
                ZUSLog(@"cập nhật: phiên bản đọc ra không phải số (store=%@, máy=%@) — không tính lượt, lần sau thử lại", storeVer, installed);
                return;
            }
        }
        ZUSWriteSharedValue(ZUS_KEY_UPDLAST, @(now));
        if (ZUSVersionCompare(storeVer, installed) <= 0) {
            ZUSWriteSharedValue(ZUS_KEY_UPDCACHE, nil);
            ZUSLog(@"cập nhật: đã kiểm tra — máy %@, store %@, kết quả: đã là bản mới nhất", installed, storeVer);
            return;
        }
        NSString *snooze = ZUSReadString(ZUS_KEY_UPDSNOOZE);
        if (snooze.length && [snooze isEqualToString:storeVer]) {
            ZUSLog(@"cập nhật: đã kiểm tra — máy %@, store %@, kết quả: có bản mới nhưng anh đã chọn Để sau cho bản này", installed, storeVer);
            return;
        }
        ZUSLog(@"cập nhật: đã kiểm tra — máy %@, store %@, kết quả: CÓ BẢN MỚI — hiện thông báo", installed, storeVer);
        NSString *relStr = relISO ?: @"";
        if (relISO.length) {
            NSDateFormatter *pf = [[NSDateFormatter alloc] init];
            pf.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
            pf.timeZone = [NSTimeZone timeZoneWithAbbreviation:@"UTC"];
            pf.dateFormat = @"yyyy-MM-dd'T'HH:mm:ss'Z'";
            NSDate *d = [pf dateFromString:relISO];
            if (d) {
                NSDateFormatter *of = [[NSDateFormatter alloc] init];
                of.dateFormat = @"dd/MM/yyyy";
                relStr = [of stringFromDate:d];
            }
        }
        // 1.4.35: lưu kết quả có-bản-mới vào kho để các
        // lần mở Zalo sau hiện lại thông báo ngay từ bản
        // lưu (kể cả khi lượt kiểm tra mạng bị mốc 24 giờ
        // chặn) — anh phản ánh bản cũ mở Zalo không thấy
        // popup, chỉ bấm kiểm tra trong bảng mới hiện.
        ZUSWriteSharedValue(ZUS_KEY_UPDCACHE, @{@"ver": storeVer, @"date": relStr});
        ZUSUpdatePresentPopup(storeVer, relStr, installed);
    }];
    [task resume];
}

// 1.4.35: đường MỞ MÁY — chạy ở mốc +7s trong %ctor,
// TRƯỚC và bất kể lượt kiểm tra mạng (lượt đó vẫn bị mốc
// 24 giờ của FIX-A giữ nguyên). Có kết quả "có bản mới"
// đã lưu thì hiện lại popup ngay; quyết định mỗi lần mở
// đều ghi log để hết cảnh im lặng như bản cũ.
static void ZUSUpdatePresentFromCache(void) {
    if (!gEnabled || !gLicensed || !gUpdCheck) {
        ZUSLog(@"cập nhật: mở máy — bỏ qua hiện thông báo từ bản lưu (bật=%d, bản quyền=%d, công tắc cập nhật=%d)", gEnabled, gLicensed, gUpdCheck);
        return;
    }
    id cache = ZUSReadObject(ZUS_KEY_UPDCACHE);
    NSDictionary *cd = [cache isKindOfClass:[NSDictionary class]] ? cache : nil;
    NSString *storeVer = [cd[@"ver"] isKindOfClass:[NSString class]] ? cd[@"ver"] : nil;
    if (!storeVer.length) {
        ZUSLog(@"cập nhật: mở máy — chưa có bản mới nào được lưu, chờ kiểm tra mạng theo lịch");
        return;
    }
    NSString *installed = ZUSVersionDotted([[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"]);
    if (ZUSVersionCompare(storeVer, installed) <= 0) {
        ZUSWriteSharedValue(ZUS_KEY_UPDCACHE, nil);
        ZUSLog(@"cập nhật: mở máy — bản lưu %@ không còn mới hơn bản máy %@, xoá lưu", storeVer, installed ?: @"(trống)");
        return;
    }
    NSString *snooze = ZUSReadString(ZUS_KEY_UPDSNOOZE);
    if (snooze.length && [snooze isEqualToString:storeVer]) {
        ZUSLog(@"cập nhật: mở máy — có bản lưu %@ nhưng anh đã chọn Để sau cho bản này, không hiện lại", storeVer);
        return;
    }
    NSString *relStr = [cd[@"date"] isKindOfClass:[NSString class]] ? cd[@"date"] : @"";
    ZUSLog(@"cập nhật: mở máy — hiện lại thông báo bản %@ từ kết quả đã lưu", storeVer);
    ZUSUpdatePresentPopup(storeVer, relStr, installed);
}

// ----- Danh bạ: dò nguồn bạn bè trong Zalo -----
// Chưa có bản đồ lớp bạn bè của Zalo (log 1.0.3 chỉ quét luồng đã-xem), nên
// bản đầu đi đường DÒ CÓ KIỂM SOÁT: thử danh sách lớp quản lý + tên hàm lấy
// bạn bè quen thuộc, đọc trường bằng KVC với danh sách khoá ứng viên, và ghi
// log toàn bộ những gì tìm thấy. Dò không ra thì log chứa bản đồ hàm "friend"
// của các lớp ứng viên để vòng sau chốt đúng nguồn — cùng cách đã crack
// luồng đã-xem ở 1.0.5/1.0.6.
static id ZUSInstanceOf(Class cls) {
    if (!cls) return nil;
    NSArray *sels = @[@"sharedInstance", @"sharedManager", @"defaultManager", @"shared", @"defaultInstance", @"manager", @"sharedCoordinator", @"defaultCoordinator", @"coordinator", @"sharedCenter", @"defaultCenter", @"center", @"sharedDataManager", @"dataManager", @"main", @"current"];
    for (NSString *s in sels) {
        SEL sel = sel_registerName(s.UTF8String);
        if (!class_getClassMethod(cls, sel)) continue;
        @try {
            id inst = ((id (*)(id, SEL))objc_msgSend)(cls, sel);
            if (inst) return inst;
        } @catch (NSException *e) {}
    }
    return nil;
}

static NSString *ZUSStringField(id obj, NSArray *keys) {
    for (NSString *k in keys) {
        @try {
            id v = [obj valueForKey:k];
            if ([v isKindOfClass:[NSString class]] && [(NSString *)v length]) return v;
            if ([v isKindOfClass:[NSNumber class]]) return [(NSNumber *)v stringValue];
            if ([v isKindOfClass:[NSURL class]]) return [(NSURL *)v absoluteString];
        } @catch (NSException *e) {}
    }
    return @"";
}

// ===== Vòng 3: bắt thực thể quản lý bạn bè qua hàm khởi tạo =====
// Log 1.1.2 đã chứng minh: FriendFlowManager không có accessor tĩnh thường
// gặp, ChatDataManager không giữ nó qua KVC (quan hệ ngược). Đường tin cậy
// nhất còn lại: móc các hàm init của FriendFlowManager và MSDataCoordinator
// ngay từ lúc tweak nạp — Zalo tạo thực thể lúc nào, thực thể được giữ yếu
// ở đây lúc đó. Các thay thế chỉ gọi bản gốc rồi ghi lại, không đổi hành vi.
static __weak id gZUSCapFFM = nil;
static __weak id gZUSCapCoord = nil;
static BOOL gZUSCapFFMLogged = NO;
static BOOL gZUSCapCoordLogged = NO;

static void ZUSCaptureInstance(BOOL isFFM, __unsafe_unretained id obj) {
    if (!obj) return;
    if (isFFM) {
        if (gZUSCapFFM != obj) {
            gZUSCapFFM = obj;
            if (!gZUSCapFFMLogged) { gZUSCapFFMLogged = YES; ZUSLog(@"danh bạ: đã bắt được thực thể FriendFlowManager qua hàm khởi tạo"); }
        }
    } else {
        if (gZUSCapCoord != obj) {
            gZUSCapCoord = obj;
            if (!gZUSCapCoordLogged) { gZUSCapCoordLogged = YES; ZUSLog(@"danh bạ: đã bắt được thực thể MSDataCoordinator qua hàm khởi tạo"); }
        }
    }
}

typedef id (*ZUSInitIMP0)(__unsafe_unretained id, SEL);
typedef id (*ZUSInitIMP1)(__unsafe_unretained id, SEL, void *);
static ZUSInitIMP0 gZUSOrigFFMInit0 = NULL;
static ZUSInitIMP0 gZUSOrigCoordInit0 = NULL;
static ZUSInitIMP1 gZUSOrigFFMInit1 = NULL;
static ZUSInitIMP1 gZUSOrigCoordInit1 = NULL;

static id ZUSCapFFMInit0(__unsafe_unretained id self, SEL _cmd) { id r = gZUSOrigFFMInit0 ? gZUSOrigFFMInit0(self, _cmd) : self; ZUSCaptureInstance(YES, r); return r; }
static id ZUSCapCoordInit0(__unsafe_unretained id self, SEL _cmd) { id r = gZUSOrigCoordInit0 ? gZUSOrigCoordInit0(self, _cmd) : self; ZUSCaptureInstance(NO, r); return r; }
static id ZUSCapFFMInit1(__unsafe_unretained id self, SEL _cmd, void *a1) { id r = gZUSOrigFFMInit1 ? gZUSOrigFFMInit1(self, _cmd, a1) : self; ZUSCaptureInstance(YES, r); return r; }
static id ZUSCapCoordInit1(__unsafe_unretained id self, SEL _cmd, void *a1) { id r = gZUSOrigCoordInit1 ? gZUSOrigCoordInit1(self, _cmd, a1) : self; ZUSCaptureInstance(NO, r); return r; }

static void ZUSHookInitsForClass(Class cls, BOOL isFFM) {
    if (!cls) { ZUSLog(@"danh bạ: không thấy lớp %@ để móc init", isFFM ? @"FriendFlowManager" : @"MSDataCoordinator"); return; }
    unsigned int count = 0;
    Method *methods = class_copyMethodList(cls, &count);
    NSMutableArray *names = [NSMutableArray array];
    BOOL hooked0 = NO, hooked1 = NO;
    for (unsigned int i = 0; i < count; i++) {
        SEL sel = method_getName(methods[i]);
        NSString *name = NSStringFromSelector(sel);
        if (![name hasPrefix:@"init"]) continue;
        [names addObject:name];
        const char *enc = method_getTypeEncoding(methods[i]);
        if (!enc || (enc[0] != '@' && enc[0] != '#')) continue;
        if (strchr(enc, '{') || strchr(enc, '(') || strchr(enc, '[')) continue;
        unsigned nargs = method_getNumberOfArguments(methods[i]);
        if (nargs == 2 && !hooked0) {
            if (isFFM) MSHookMessageEx(cls, sel, (IMP)ZUSCapFFMInit0, (IMP *)&gZUSOrigFFMInit0);
            else MSHookMessageEx(cls, sel, (IMP)ZUSCapCoordInit0, (IMP *)&gZUSOrigCoordInit0);
            hooked0 = YES;
        } else if (nargs == 3 && !hooked1) {
            if (isFFM) MSHookMessageEx(cls, sel, (IMP)ZUSCapFFMInit1, (IMP *)&gZUSOrigFFMInit1);
            else MSHookMessageEx(cls, sel, (IMP)ZUSCapCoordInit1, (IMP *)&gZUSOrigCoordInit1);
            hooked1 = YES;
        }
    }
    if (methods) free(methods);
    if (!hooked0 && !names.count) {
        // Lớp không khai init riêng: móc -init thừa kế, chỉ áp cho lớp này.
        SEL sel = @selector(init);
        if (isFFM) { MSHookMessageEx(cls, sel, (IMP)ZUSCapFFMInit0, (IMP *)&gZUSOrigFFMInit0); hooked0 = YES; }
        else { MSHookMessageEx(cls, sel, (IMP)ZUSCapCoordInit0, (IMP *)&gZUSOrigCoordInit0); hooked0 = YES; }
    }
    ZUSLog(@"danh bạ: %@ — các hàm init: %@; đã móc bắt thực thể: %@",
           NSStringFromClass(cls),
           names.count ? [names componentsJoinedByString:@", "] : @"(không có init riêng)",
           (hooked0 || hooked1) ? @"có" : @"không");
}

static void ZUSInstallCaptureHooks(void) {
    ZUSHookInitsForClass(objc_getClass("FriendFlowManager"), YES);
    ZUSHookInitsForClass(objc_getClass("MSDataCoordinator"), NO);
}

// Dump tên + lớp của các thuộc tính CÓ giá trị của một thực thể (mỗi lớp một
// lần) — để tìm khoá giữ FriendFlowManager bên trong MSDataCoordinator.
static void ZUSDiagDumpProperties(__unsafe_unretained id obj, NSString *label) {
    if (!obj) return;
    static NSMutableSet *done = nil;
    if (!done) done = [NSMutableSet set];
    NSString *cn = NSStringFromClass([obj class]);
    if ([done containsObject:cn]) return;
    [done addObject:cn];
    unsigned int count = 0;
    objc_property_t *props = class_copyPropertyList([obj class], &count);
    NSMutableArray *parts = [NSMutableArray array];
    for (unsigned int i = 0; i < count; i++) {
        NSString *pn = @(property_getName(props[i]));
        id v = nil;
        @try { v = [obj valueForKey:pn]; } @catch (NSException *e) {}
        if (v) [parts addObject:[NSString stringWithFormat:@"%@=%@", pn, NSStringFromClass([v class])]];
        if (parts.count >= 40) break;
    }
    if (props) free(props);
    ZUSLog(@"danh bạ: thuộc tính có giá trị của %@: %@", label, [parts componentsJoinedByString:@", "]);
}

static NSDictionary *ZUSFriendDict(id f) {
    // 1.1.4: tên trường THẬT của BuddyEntity là chữ thường (log 1.1.3 đã
    // dump đủ): displayname, zaloid, userid, avatarurl, contactname,
    // mobile. Danh sách cũ dùng camelCase nên KVC không chạm được trường
    // nào — lấy được 266 bạn mà trích ra toàn rỗng.
    NSString *name = ZUSStringField(f, @[@"displayname", @"contactname", @"displayName", @"name", @"fullName", @"zaloName", @"newusername", @"username"]);
    NSString *fid  = ZUSStringField(f, @[@"zaloid", @"userid", @"zaloId", @"userId", @"uid", @"userID", @"friendId", @"id"]);
    NSString *phone = ZUSStringField(f, @[@"mobile", @"phoneNumber", @"phone", @"mobileNumber", @"_rawPhonenumber", @"rawPhonenumber"]);
    NSString *avatar = ZUSStringField(f, @[@"avatarurl", @"bgavatarurl", @"avatarURL", @"avatarUrl", @"avatar", @"avatarPath", @"avatarLink"]);
    return @{@"name": name, @"id": fid, @"phone": phone, @"avatar": avatar};
}

static NSArray *ZUSFriendsFromManager(id inst, NSString *srcName) {
    if (!inst) return nil;
    NSArray *listSels = @[@"cloneFriendList", @"copySortedFriendsArray", @"copySortedNonBlockedFriendsArray", @"copyNonBlockedFriendsDictionary", @"copyZaloContactNewFriendDictionary", @"nonBlockedFriendSortedArray", @"getNewFriendArray", @"friendList", @"allFriends", @"friends", @"getFriendList", @"getAllFriends", @"listFriends", @"getFriends", @"friendArray", @"allContacts", @"contacts"];
    for (NSString *sn in listSels) {
        SEL sel = sel_registerName(sn.UTF8String);
        if (![inst respondsToSelector:sel]) continue;
        @try {
            id r = ((id (*)(id, SEL))objc_msgSend)(inst, sel);
            NSArray *arr = nil;
            if ([r isKindOfClass:[NSArray class]]) arr = r;
            else if ([r isKindOfClass:[NSSet class]]) arr = [(NSSet *)r allObjects];
            else if ([r isKindOfClass:[NSDictionary class]]) {
                NSMutableArray *flat = [NSMutableArray array];
                for (id v in [(NSDictionary *)r allValues]) {
                    if ([v isKindOfClass:[NSArray class]]) [flat addObjectsFromArray:v];
                    else if ([v isKindOfClass:[NSSet class]]) [flat addObjectsFromArray:[(NSSet *)v allObjects]];
                    else [flat addObject:v];
                }
                arr = flat;
            }
            if (arr.count) {
                ZUSLog(@"danh bạ: lấy được %lu bạn từ %@.%@", (unsigned long)arr.count, srcName, sn);
                ZUSWriteSharedValue(ZUS_DIAG_FRIENDSRC, [NSString stringWithFormat:@"%@.%@", srcName, sn]);
                return arr;
            }
            if (r) ZUSLog(@"danh bạ: %@.%@ có tồn tại nhưng trả về %@ (rỗng hoặc chưa sẵn sàng)", srcName, sn, NSStringFromClass([r class]));
        } @catch (NSException *e) {}
    }
    return nil;
}

static NSArray *ZUSCollectFriends(void) {
    // Vòng 3 (1.1.3): bám thực thể BẮT ĐƯỢC qua init trước (tin cậy nhất),
    // rồi accessor tĩnh nới rộng, rồi MSDataCoordinator (dump thuộc tính +
    // KVC nhiều khoá), cuối cùng mới là các đường cũ của vòng 1–2.
    Class ffmCls = objc_getClass("FriendFlowManager");
    if (gZUSCapFFM) {
        NSArray *r = ZUSFriendsFromManager(gZUSCapFFM, @"FriendFlowManager(bắt qua init)");
        if (r) return r;
    }
    if (ffmCls) {
        id inst = ZUSInstanceOf(ffmCls);
        if (inst) {
            NSArray *r = ZUSFriendsFromManager(inst, @"FriendFlowManager");
            if (r) return r;
        } else {
            ZUSLog(@"danh bạ: không lấy được thực thể FriendFlowManager qua các hàm shared thường gặp");
        }
    }
    Class coordCls = objc_getClass("MSDataCoordinator");
    id coord = gZUSCapCoord;
    if (!coord && coordCls) coord = ZUSInstanceOf(coordCls);
    if (coord) {
        ZUSDiagDumpProperties(coord, @"MSDataCoordinator");
        for (NSString *key in @[@"friendFlowManager", @"friendManager", @"friendFlowMgr", @"friendMgr", @"flowManager", @"friendFlow", @"ffManager", @"friendsManager"]) {
            id sub = nil;
            @try { sub = [coord valueForKey:key]; } @catch (NSException *e) {}
            if (sub) {
                NSArray *r = ZUSFriendsFromManager(sub, [@"MSDataCoordinator." stringByAppendingString:key]);
                if (r) return r;
            }
        }
        NSArray *r = ZUSFriendsFromManager(coord, @"MSDataCoordinator");
        if (r) return r;
    }
    for (NSString *hostName in @[@"ChatDataManager", @"MSDataCoordinator"]) {
        Class hostCls = objc_getClass(hostName.UTF8String);
        if (!hostCls) continue;
        id host = ZUSInstanceOf(hostCls);
        if (!host) continue;
        id ffm = nil;
        @try { ffm = [host valueForKey:@"friendFlowManager"]; } @catch (NSException *e) {}
        if (!ffm) { @try { ffm = [host valueForKey:@"friendManager"]; } @catch (NSException *e) {} }
        if (ffm) {
            NSArray *r = ZUSFriendsFromManager(ffm, [hostName stringByAppendingString:@".friendFlowManager"]);
            if (r) return r;
        } else {
            ZUSLog(@"danh bạ: %@ không lộ friendFlowManager qua KVC", hostName);
        }
    }
    // Dự phòng: quét chung các lớp quản lý như vòng 1.
    NSArray *classNames = @[@"FriendDataManager", @"FriendFlowManager", @"FriendRequestManager", @"FriendManager", @"ZAFriendManager", @"MSDataCoordinator", @"ChatDataManager"];
    for (NSString *cn in classNames) {
        Class cls = objc_getClass(cn.UTF8String);
        if (!cls) continue;
        id inst = ZUSInstanceOf(cls);
        if (!inst) continue;
        NSArray *r = ZUSFriendsFromManager(inst, cn);
        if (r) return r;
    }
    ZUSLog(@"danh bạ: chưa dò được nguồn bạn bè — bản đồ hàm friend của các lớp ứng viên:");
    for (NSString *cn in classNames) {
        Class cls = objc_getClass(cn.UTF8String);
        if (!cls) continue;
        unsigned n = 0; Method *list = class_copyMethodList(cls, &n);
        NSMutableArray *names = [NSMutableArray array];
        for (unsigned i = 0; i < n; i++) {
            NSString *mn = NSStringFromSelector(method_getName(list[i]));
            if ([mn.lowercaseString containsString:@"friend"]) [names addObject:mn];
        }
        free(list);
        if (names.count) ZUSLog(@"danh bạ: %@ có các hàm friend: %@", cn, [names componentsJoinedByString:@", "]);
    }
    // Bản đồ hàm LỚP (nơi accessor tĩnh thật sự sống) của hai lớp trọng điểm.
    for (NSString *cn in @[@"FriendFlowManager", @"MSDataCoordinator"]) {
        Class cls = objc_getClass(cn.UTF8String);
        if (!cls) continue;
        unsigned n = 0; Method *list = class_copyMethodList(object_getClass(cls), &n);
        NSMutableArray *names = [NSMutableArray array];
        for (unsigned i = 0; i < n; i++) [names addObject:NSStringFromSelector(method_getName(list[i]))];
        free(list);
        if (names.count) ZUSLog(@"danh bạ: hàm lớp của %@: %@", cn, [names componentsJoinedByString:@", "]);
    }
    return nil;
}

static NSString *ZUSCSVEscape(NSString *s) {
    if (![s containsString:@","] && ![s containsString:@"\""] && ![s containsString:@"\n"]) return s;
    return [NSString stringWithFormat:@"\"%@\"", [s stringByReplacingOccurrencesOfString:@"\"" withString:@"\"\""]];
}

static NSArray *gZUSLastBackupFiles = nil;

// ----- 1.3.0: theo dõi thay đổi bạn bè -----
// Mỗi lần sao lưu danh bạ, đối chiếu với mốc gần nhất: ai biến mất khỏi
// danh sách, ai mới xuất hiện, ai đổi tên / ảnh đại diện. Kết quả cộng dồn
// vào khoá friendChanges để xem lại ở tab Dữ liệu; mốc cập nhật sau mỗi
// lần đối chiếu. Link avatar được so sau khi bỏ phần tham số truy vấn —
// link CDN của Zalo hay đổi chữ ký, so nguyên link sẽ báo đổi ảnh giả.
static void ZUSFriendTrackCompare(NSArray *friends) {
    @try {
        NSMutableDictionary *byId = [NSMutableDictionary dictionary];
        for (NSDictionary *d in friends) if ([d[@"id"] length]) byId[d[@"id"]] = d;
        if (!byId.count) return;
        NSDateFormatter *df = [[NSDateFormatter alloc] init];
        df.dateFormat = @"dd/MM/yyyy HH:mm";
        NSString *now = [df stringFromDate:[NSDate date]];
        id snap = ZUSReadObject(ZUS_KEY_FRIENDSNAP);
        if (![snap isKindOfClass:[NSDictionary class]] || ![snap[@"friends"] isKindOfClass:[NSArray class]]) {
            ZUSWriteSharedValue(ZUS_KEY_FRIENDSNAP, @{@"date": now, @"friends": friends});
            ZUSLog(@"theo dõi bạn bè: đã lưu mốc đầu (%lu bạn) — từ lần sao lưu sau sẽ đối chiếu thay đổi", (unsigned long)friends.count);
            return;
        }
        NSMutableDictionary *oldById = [NSMutableDictionary dictionary];
        for (NSDictionary *d in snap[@"friends"]) if ([d[@"id"] length]) oldById[d[@"id"]] = d;
        NSMutableArray *changes = [NSMutableArray array];
        for (NSString *fid in oldById) {
            NSDictionary *o = oldById[fid];
            NSDictionary *nw = byId[fid];
            if (!nw) {
                [changes addObject:@{@"date": now, @"type": @"gone", @"name": o[@"name"] ?: @"", @"id": fid,
                                     @"detail": @"Không còn trong danh sách bạn bè (huỷ kết bạn / bị chặn / đổi tài khoản)"}];
            } else {
                if (![o[@"name"] isEqualToString:nw[@"name"] ?: @""])
                    [changes addObject:@{@"date": now, @"type": @"renamed", @"name": nw[@"name"] ?: @"", @"id": fid,
                                         @"detail": [NSString stringWithFormat:@"Đổi tên: %@ → %@", o[@"name"] ?: @"", nw[@"name"] ?: @""]}];
                NSString *oa = [[o[@"avatar"] componentsSeparatedByString:@"?"] firstObject] ?: @"";
                NSString *na = [[nw[@"avatar"] componentsSeparatedByString:@"?"] firstObject] ?: @"";
                if (![oa isEqualToString:na])
                    [changes addObject:@{@"date": now, @"type": @"avatar", @"name": nw[@"name"] ?: @"", @"id": fid,
                                         @"detail": @"Đổi ảnh đại diện"}];
            }
        }
        for (NSString *fid in byId)
            if (!oldById[fid])
                [changes addObject:@{@"date": now, @"type": @"new", @"name": byId[fid][@"name"] ?: @"", @"id": fid,
                                     @"detail": @"Bạn mới xuất hiện trong danh sách"}];
        if (changes.count) {
            NSMutableArray *all = [NSMutableArray array];
            id old = ZUSReadObject(ZUS_KEY_FRIENDCHG);
            if ([old isKindOfClass:[NSArray class]]) [all addObjectsFromArray:old];
            for (NSDictionary *c in changes) [all insertObject:c atIndex:0];
            while (all.count > 500) [all removeLastObject];
            ZUSWriteSharedValue(ZUS_KEY_FRIENDCHG, all);
        }
        ZUSWriteSharedValue(ZUS_KEY_FRIENDSNAP, @{@"date": now, @"friends": friends});
        ZUSLog(@"theo dõi bạn bè: đối chiếu xong — %lu thay đổi (mốc %@, %lu bạn; hiện %lu bạn)",
               (unsigned long)changes.count, snap[@"date"] ?: @"", (unsigned long)oldById.count, (unsigned long)byId.count);
    } @catch (NSException *e) { ZUSLog(@"theo dõi bạn bè: lỗi đối chiếu: %@", e.name); }
}

static NSString *ZUSBackupContacts(void) {
    NSArray *raw = ZUSCollectFriends();
    if (!raw.count) return @"Chưa dò được danh sách bạn bè trong Zalo. Bật 'Ghi log gỡ lỗi', thử lại rồi gửi file ZUS.log — trong log có bản đồ hàm bạn bè để em chốt đúng nguồn cho vòng sau.";
    NSMutableArray *friends = [NSMutableArray array];
    for (id f in raw) {
        NSDictionary *d = ZUSFriendDict(f);
        if ([d[@"id"] length] || [d[@"name"] length]) [friends addObject:d];
    }
    if (!friends.count && raw.count) {
        // Lấy được danh sách nhưng trích trường ra rỗng: ghi lại lớp và
        // thuộc tính của phần tử đầu để vòng sau chốt đúng tên trường.
        id f0 = raw[0];
        NSMutableArray *props = [NSMutableArray array];
        unsigned pc = 0; objc_property_t *pl = class_copyPropertyList([f0 class], &pc);
        for (unsigned i = 0; i < pc; i++) [props addObject:@(property_getName(pl[i]))];
        free(pl);
        ZUSLog(@"danh bạ: lấy được %lu phần tử (lớp %@) nhưng trích tên/mã đều rỗng — thuộc tính của phần tử: %@", (unsigned long)raw.count, NSStringFromClass([f0 class]), [props componentsJoinedByString:@", "]);
    }
    ZUSFriendTrackCompare(friends);
    NSString *docs = ZUSDocsPath();
    // 1.1.5 (anh yêu cầu): mỗi bản sao lưu mang hậu tố ngày-giờ riêng,
    // không ghi đè bản trước — khôi phục thì chọn từ danh sách các bản.
    NSDateFormatter *bf = [[NSDateFormatter alloc] init];
    bf.dateFormat = @"yyyyMMdd-HHmmss";
    NSString *base = [NSString stringWithFormat:@"ZUS-Contacts-%@", [bf stringFromDate:[NSDate date]]];
    NSString *jsonPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".json"]];
    NSString *csvPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".csv"]];
    NSString *vcfPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".vcf"]];
    NSData *json = [NSJSONSerialization dataWithJSONObject:friends options:NSJSONWritingPrettyPrinted error:nil];
    [json writeToFile:jsonPath atomically:YES];
    NSMutableString *csv = [NSMutableString stringWithString:@"name,zalo_id,phone,avatar\n"];
    for (NSDictionary *d in friends)
        [csv appendFormat:@"%@,%@,%@,%@\n", ZUSCSVEscape(d[@"name"]), ZUSCSVEscape(d[@"id"]), ZUSCSVEscape(d[@"phone"]), ZUSCSVEscape(d[@"avatar"])];
    [csv writeToFile:csvPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    NSMutableString *vcf = [NSMutableString string];
    for (NSDictionary *d in friends) {
        if (![d[@"name"] length]) continue;
        [vcf appendFormat:@"BEGIN:VCARD\nVERSION:3.0\nFN:%@\n", d[@"name"]];
        if ([d[@"phone"] length]) [vcf appendFormat:@"TEL;TYPE=CELL:%@\n", d[@"phone"]];
        if ([d[@"id"] length]) [vcf appendFormat:@"NOTE:Mã Zalo: %@\n", d[@"id"]];
        [vcf appendString:@"END:VCARD\n"];
    }
    [vcf writeToFile:vcfPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    ZUSWriteSharedValue(ZUS_DIAG_FRIENDS, @(friends.count));
    gZUSLastBackupFiles = @[jsonPath, csvPath, vcfPath];
    ZUSLog(@"danh bạ: đã sao lưu %lu bạn vào %@", (unsigned long)friends.count, jsonPath);
    return [NSString stringWithFormat:@"Đã sao lưu %lu bạn bè.\n\nFile nằm trong Documents của Zalo:\n%@\n%@\n%@", (unsigned long)friends.count, jsonPath, csvPath, vcfPath];
}

// Mọi bản sao lưu đang có trong Documents (mới nhất trước), gồm cả bản
// tên cũ ZUS-Contacts.json của các bản ZUS trước 1.1.5.
static NSArray *ZUSBackupFileList(void) {
    NSString *docs = ZUSDocsPath();
    NSArray *all = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:docs error:nil];
    NSMutableArray *out = [NSMutableArray array];
    for (NSString *f in all)
        if ([f hasPrefix:@"ZUS-Contacts"] && [f hasSuffix:@".json"])
            [out addObject:[docs stringByAppendingPathComponent:f]];
    [out sortUsingComparator:^NSComparisonResult(NSString *a, NSString *b) {
        NSDate *da = [[[NSFileManager defaultManager] attributesOfItemAtPath:a error:nil] fileModificationDate];
        NSDate *db = [[[NSFileManager defaultManager] attributesOfItemAtPath:b error:nil] fileModificationDate];
        return [(db ?: [NSDate distantPast]) compare:(da ?: [NSDate distantPast])];
    }];
    return out;
}

static NSArray *ZUSMissingFriendsFromPath(NSString *path) {
    NSData *data = [NSData dataWithContentsOfFile:path];
    if (!data) return nil;
    NSArray *backup = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if (![backup isKindOfClass:[NSArray class]]) return nil;
    NSArray *raw = ZUSCollectFriends();
    NSMutableSet *current = [NSMutableSet set];
    for (id f in raw) {
        NSString *fid = ZUSFriendDict(f)[@"id"];
        if (fid.length) [current addObject:fid];
    }
    NSMutableArray *missing = [NSMutableArray array];
    for (NSDictionary *d in backup) {
        NSString *fid = d[@"id"];
        if (fid.length && ![current containsObject:fid]) [missing addObject:d];
    }
    return missing;
}

@interface ZUSMissingFriendsController : UITableViewController
@property (nonatomic, strong) NSArray *zusMissing;
@end

@implementation ZUSMissingFriendsController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Bạn bè đã mất khỏi danh bạ";
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.zusMissing.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"zm"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"zm"];
    NSDictionary *d = self.zusMissing[(NSUInteger)indexPath.row];
    cell.textLabel.text = [d[@"name"] length] ? d[@"name"] : d[@"id"];
    NSMutableArray *parts = [NSMutableArray array];
    if ([d[@"phone"] length]) [parts addObject:d[@"phone"]];
    if ([d[@"id"] length]) [parts addObject:[NSString stringWithFormat:@"Mã Zalo: %@", d[@"id"]]];
    cell.detailTextLabel.text = [parts componentsJoinedByString:@" • "];
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return @"Chạm vào một người: có số điện thoại thì mở trang Zalo của họ để kết bạn lại; chỉ có mã thì chép mã để tìm.";
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *d = self.zusMissing[(NSUInteger)indexPath.row];
    NSString *phone = d[@"phone"];
    if (phone.length) {
        NSString *clean = [[phone componentsSeparatedByCharactersInSet:[[NSCharacterSet decimalDigitCharacterSet] invertedSet]] componentsJoinedByString:@""];
        NSURL *url = [NSURL URLWithString:[NSString stringWithFormat:@"https://zalo.me/%@", clean]];
        [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:nil];
    } else {
        [UIPasteboard generalPasteboard].string = d[@"id"];
        UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Đã chép mã Zalo" message:@"Dán mã này vào ô tìm kiếm của Zalo để tìm và kết bạn lại." preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:a animated:YES completion:nil];
    }
}

@end


// 1.4.6: tra tên theo mã trong danh bạ bạn bè (đường BuddyEntity đã
// kiểm chứng: zaloid/userid → displayname/contactname). Bản đồ dựng
// một lần mỗi phiên, dùng lại cho mọi thẻ kho.
static NSMutableDictionary *gVaultNameMap = nil;
static NSString *ZUSVaultNameForUid(NSString *uid) {
    if (!uid.length) return nil;
    if (!gVaultNameMap) {
        gVaultNameMap = [NSMutableDictionary dictionary];
        @try {
            NSArray *raw = ZUSCollectFriends();
            for (id f in raw) {
                NSDictionary *d = ZUSFriendDict(f);
                NSString *fid = d[@"id"], *nm = d[@"name"];
                if (fid.length && nm.length) gVaultNameMap[fid] = nm;
            }
        } @catch (NSException *e) {}
        ZUSLog(@"kho thu hồi: bản đồ tên danh bạ dựng xong — %lu mã", (unsigned long)gVaultNameMap.count);
    }
    return gVaultNameMap[uid];
}

@interface ZUSVaultController : UITableViewController
@property (nonatomic, strong) NSArray *zusEntries;
@end

@implementation ZUSVaultController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Kho tin đã thu hồi";
    // 1.3.5: trang kho theo mẫu cinematic đã duyệt — nền tinh vân + thẻ kính.
    UIImageView *bgv = [[UIImageView alloc] initWithImage:ZUSAssetImage(@"bg")];
    bgv.contentMode = UIViewContentModeScaleAspectFill;
    bgv.clipsToBounds = YES;
    self.tableView.backgroundView = bgv;
    self.tableView.backgroundColor = [UIColor colorWithRed:0.02 green:0.03 blue:0.08 alpha:1.0];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 118;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.zusEntries.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = [UIColor clearColor];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    NSDictionary *e = self.zusEntries[(NSUInteger)indexPath.row];
  @try {
    // 1.4.6: tên người gửi tra bổ sung theo mã trong danh bạ khi thẻ
    // chưa có tên; tên đoạn cá nhân tra theo mã đoạn (mã đoạn 1-1
    // chính là mã của đối tác) → chốt luôn nhãn Cá nhân.
    NSString *senderName = e[@"sender"];
    if (![senderName length] && [e[@"suid"] length]) senderName = ZUSVaultNameForUid(e[@"suid"]) ?: @"";
    NSString *chatName = e[@"chat"];
    NSString *typeLabel = [e[@"gtype"] isEqualToString:@"group"] ? @"Nhóm" : ([e[@"gtype"] isEqualToString:@"single"] ? @"Cá nhân" : nil);
    if (![chatName length] && [e[@"thread"] length]) {
        NSString *tn = ZUSVaultNameForUid(e[@"thread"]);
        if (tn.length) { chatName = tn; if (!typeLabel) typeLabel = @"Cá nhân"; }
    }
    NSString *name = [senderName length] ? senderName : ([chatName length] ? chatName : @"Đoạn chat");
    NSMutableArray *subParts = [NSMutableArray array];
    if (typeLabel) [subParts addObject:typeLabel];
    if ([chatName length] && ![chatName isEqualToString:name]) [subParts addObject:[NSString stringWithFormat:@"trong %@", chatName]];
    NSString *sub = subParts.count ? [subParts componentsJoinedByString:@" · "] : nil;
    UIView *card = [[UIView alloc] initWithFrame:CGRectZero];
    card.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.09];
    card.layer.cornerRadius = 18;
    card.layer.borderWidth = 1;
    card.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.20].CGColor;
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [cell.contentView addSubview:card];
    UIView *av = [[UIView alloc] initWithFrame:CGRectZero];
    av.backgroundColor = [UIColor colorWithRed:0.38 green:0.56 blue:1.0 alpha:0.35];
    av.layer.cornerRadius = 23;
    av.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *ini = [[UILabel alloc] initWithFrame:CGRectZero];
    ini.text = name.length ? [[name substringToIndex:1] uppercaseString] : @"?";
    ini.font = [UIFont systemFontOfSize:19 weight:UIFontWeightBold];
    ini.textColor = [UIColor whiteColor];
    ini.textAlignment = NSTextAlignmentCenter;
    ini.translatesAutoresizingMaskIntoConstraints = NO;
    [av addSubview:ini];
    [card addSubview:av];
    UILabel *nl = [[UILabel alloc] initWithFrame:CGRectZero];
    nl.text = name;
    nl.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    nl.textColor = [UIColor whiteColor];
    nl.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:nl];
    UILabel *subL = nil;
    if (sub) {
        subL = [[UILabel alloc] initWithFrame:CGRectZero];
        subL.text = sub;
        subL.font = [UIFont systemFontOfSize:12.5];
        subL.textColor = [UIColor colorWithRed:0.55 green:0.70 blue:1.0 alpha:1.0];
        subL.translatesAutoresizingMaskIntoConstraints = NO;
        [card addSubview:subL];
    }
    UILabel *tm = [[UILabel alloc] initWithFrame:CGRectZero];
    tm.text = e[@"time"];
    tm.font = [UIFont systemFontOfSize:12];
    tm.textColor = [UIColor colorWithWhite:1.0 alpha:0.55];
    tm.textAlignment = NSTextAlignmentRight;
    tm.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:tm];
    UILabel *tx = [[UILabel alloc] initWithFrame:CGRectZero];
    tx.text = [e[@"text"] length] ? [NSString stringWithFormat:@"\u201C%@\u201D", e[@"text"]] : @"(tin media — chạm để lấy link)";
    tx.font = [UIFont systemFontOfSize:15];
    tx.textColor = [UIColor colorWithWhite:1.0 alpha:0.92];
    tx.numberOfLines = 0;
    tx.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:tx];
    UILabel *md = nil;
    if ([e[@"url"] length]) {
        md = [[UILabel alloc] initWithFrame:CGRectZero];
        md.text = @"Có link media — chạm để chép";
        md.font = [UIFont systemFontOfSize:12];
        md.textColor = [UIColor colorWithRed:0.55 green:0.70 blue:1.0 alpha:1.0];
        md.translatesAutoresizingMaskIntoConstraints = NO;
        [card addSubview:md];
    }
    NSMutableArray *cs = [NSMutableArray arrayWithObjects:
        [card.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:6],
        [card.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-6],
        [card.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
        [card.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
        [av.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:14],
        [av.topAnchor constraintEqualToAnchor:card.topAnchor constant:14],
        [av.widthAnchor constraintEqualToConstant:46],
        [av.heightAnchor constraintEqualToConstant:46],
        [ini.topAnchor constraintEqualToAnchor:av.topAnchor],
        [ini.bottomAnchor constraintEqualToAnchor:av.bottomAnchor],
        [ini.leadingAnchor constraintEqualToAnchor:av.leadingAnchor],
        [ini.trailingAnchor constraintEqualToAnchor:av.trailingAnchor],
        [nl.leadingAnchor constraintEqualToAnchor:av.trailingAnchor constant:12],
        [nl.topAnchor constraintEqualToAnchor:card.topAnchor constant:16],
        [tm.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-14],
        [tm.centerYAnchor constraintEqualToAnchor:nl.centerYAnchor],
        [tm.widthAnchor constraintEqualToConstant:80],
        [nl.trailingAnchor constraintEqualToAnchor:tm.leadingAnchor constant:-8],
        [tx.leadingAnchor constraintEqualToAnchor:nl.leadingAnchor],
        [tx.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-14],
        nil];
    if (subL) {
        [cs addObject:[subL.leadingAnchor constraintEqualToAnchor:nl.leadingAnchor]];
        [cs addObject:[subL.topAnchor constraintEqualToAnchor:nl.bottomAnchor constant:1]];
        [cs addObject:[subL.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-14]];
        [cs addObject:[tx.topAnchor constraintEqualToAnchor:subL.bottomAnchor constant:5]];
    } else {
        [cs addObject:[tx.topAnchor constraintEqualToAnchor:nl.bottomAnchor constant:5]];
    }
    if (md) {
        [cs addObject:[md.leadingAnchor constraintEqualToAnchor:nl.leadingAnchor]];
        [cs addObject:[md.topAnchor constraintEqualToAnchor:tx.bottomAnchor constant:4]];
        [cs addObject:[md.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-13]];
    } else {
        [cs addObject:[tx.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-14]];
    }
    [NSLayoutConstraint activateConstraints:cs];
    return cell;
  } @catch (NSException *ex) {
    ZUSLog(@"kho tin: NGOẠI LỆ dựng thẻ: %@ — %@", ex.name, ex.reason);
    UITableViewCell *plain = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    plain.backgroundColor = [UIColor clearColor];
    plain.textLabel.textColor = [UIColor whiteColor];
    plain.textLabel.numberOfLines = 0;
    plain.textLabel.text = [e[@"text"] length] ? e[@"text"] : @"(tin media)";
    return plain;
  }
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return @"Các tin bị đối phương thu hồi mà ZUS đã chặn và cất lại. Chạm vào một tin để chép nội dung hoặc link media.";
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *e = self.zusEntries[(NSUInteger)indexPath.row];
    NSString *val = [e[@"url"] length] ? e[@"url"] : e[@"text"];
    if (!val.length) return;
    [UIPasteboard generalPasteboard].string = val;
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Đã chép" message:val preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

@end


@interface ZUSFriendChangesController : UITableViewController
@property (nonatomic, strong) NSArray *zusChanges;
@end

@implementation ZUSFriendChangesController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Thay đổi bạn bè";
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.zusChanges.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"zfc"];
    if (!cell) cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:@"zfc"];
    NSDictionary *e = self.zusChanges[(NSUInteger)indexPath.row];
    NSString *label = @"THAY ĐỔI";
    if ([e[@"type"] isEqualToString:@"gone"]) label = @"ĐÃ MẤT";
    else if ([e[@"type"] isEqualToString:@"new"]) label = @"BẠN MỚI";
    else if ([e[@"type"] isEqualToString:@"renamed"]) label = @"ĐỔI TÊN";
    else if ([e[@"type"] isEqualToString:@"avatar"]) label = @"ĐỔI ẢNH";
    cell.textLabel.text = [NSString stringWithFormat:@"%@ — %@", label, [e[@"name"] length] ? e[@"name"] : (e[@"id"] ?: @"")];
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ — %@", e[@"date"] ?: @"", e[@"detail"] ?: @""];
    cell.detailTextLabel.numberOfLines = 2;
    return cell;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return @"ZUS đối chiếu danh bạ mỗi lần anh sao lưu: ai biến mất khỏi danh sách bạn, ai mới thêm, ai đổi tên hoặc ảnh đại diện. Lần sao lưu đầu tiên chỉ lưu mốc, chưa có thay đổi để báo.";
}

@end

// ----- 1.3.0: dò kho lưu tin + sao lưu tin nhắn / lịch sử cuộc gọi -----
// Khác danh bạ (có sẵn trong bộ nhớ + hàm đưa cả danh sách), tin nhắn nằm
// trong kho dữ liệu trên đĩa của Zalo. Bản này: (1) liệt kê các file cơ sở
// dữ liệu trong vùng chứa, mở BẢN SAO chỉ-đọc, ghi cấu trúc bảng/cột vào
// ZUS.log; (2) nhận diện được bảng tin nhắn / cuộc gọi theo tên cột thì
// xuất file sao lưu ngay; chưa nhận diện được thì bản đồ cấu trúc đã nằm
// trong log cho vòng sau. TUYỆT ĐỐI không ghi vào kho của Zalo — mọi lần
// mở đều mở trên bản sao trong thư mục tạm.

static NSMutableDictionary *gZUSStoreSchema = nil; // path -> { bang: [cot] }
static NSArray *gZUSLastMsgFiles = nil;
static NSArray *gZUSLastCallFiles = nil;
static NSArray *gZUSLastAllFiles = nil;
static BOOL gZUSStoreProbed = NO;
static NSString *ZUSExportProfile(void);

static NSString *ZUSQuoteIdent(NSString *s) {
    return [NSString stringWithFormat:@"\"%@\"", [s stringByReplacingOccurrencesOfString:@"\"" withString:@"\"\""]];
}

static NSDictionary *ZUSSQLiteSchema(NSString *dbPath) {
    NSString *tmp = [NSTemporaryDirectory() stringByAppendingPathComponent:
        [NSString stringWithFormat:@"zusprobe-%ld-%@", (long)[[NSDate date] timeIntervalSince1970], [dbPath lastPathComponent]]];
    NSFileManager *fm = [NSFileManager defaultManager];
    [fm copyItemAtPath:dbPath toPath:tmp error:nil];
    [fm copyItemAtPath:[dbPath stringByAppendingString:@"-wal"] toPath:[tmp stringByAppendingString:@"-wal"] error:nil];
    [fm copyItemAtPath:[dbPath stringByAppendingString:@"-shm"] toPath:[tmp stringByAppendingString:@"-shm"] error:nil];
    sqlite3 *db = NULL;
    NSMutableDictionary *schema = [NSMutableDictionary dictionary];
    if (sqlite3_open_v2([tmp fileSystemRepresentation], &db, SQLITE_OPEN_READONLY, NULL) == SQLITE_OK) {
        sqlite3_stmt *st = NULL;
        if (sqlite3_prepare_v2(db, "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'", -1, &st, NULL) == SQLITE_OK) {
            while (sqlite3_step(st) == SQLITE_ROW) {
                const unsigned char *tn = sqlite3_column_text(st, 0);
                if (!tn) continue;
                NSString *table = [NSString stringWithUTF8String:(const char *)tn];
                sqlite3_stmt *ps = NULL;
                NSString *q = [NSString stringWithFormat:@"PRAGMA table_info(%@)", ZUSQuoteIdent(table)];
                NSMutableArray *cols = [NSMutableArray array];
                if (sqlite3_prepare_v2(db, [q UTF8String], -1, &ps, NULL) == SQLITE_OK) {
                    while (sqlite3_step(ps) == SQLITE_ROW) {
                        const unsigned char *cn = sqlite3_column_text(ps, 1);
                        if (cn) [cols addObject:[NSString stringWithUTF8String:(const char *)cn]];
                    }
                    sqlite3_finalize(ps);
                }
                schema[table] = cols;
            }
            sqlite3_finalize(st);
        }
        sqlite3_close(db);
    } else {
        ZUSLog(@"kho tin: mở không được %@ (%s)", [dbPath lastPathComponent], db ? sqlite3_errmsg(db) : "no handle");
        if (db) sqlite3_close(db);
    }
    [fm removeItemAtPath:tmp error:nil];
    [fm removeItemAtPath:[tmp stringByAppendingString:@"-wal"] error:nil];
    [fm removeItemAtPath:[tmp stringByAppendingString:@"-shm"] error:nil];
    return schema;
}

static NSArray *ZUSSQLiteTableNames(NSString *dbPath) {
    sqlite3 *db = NULL;
    NSMutableArray *names = nil;
    if (sqlite3_open_v2([dbPath fileSystemRepresentation], &db, SQLITE_OPEN_READONLY, NULL) == SQLITE_OK) {
        names = [NSMutableArray array];
        sqlite3_stmt *st = NULL;
        if (sqlite3_prepare_v2(db, "SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'", -1, &st, NULL) == SQLITE_OK) {
            while (sqlite3_step(st) == SQLITE_ROW) {
                const unsigned char *tn = sqlite3_column_text(st, 0);
                if (tn) [names addObject:[NSString stringWithUTF8String:(const char *)tn]];
            }
            sqlite3_finalize(st);
        }
        sqlite3_close(db);
    }
    return names;
}

static NSArray *ZUSEnumerateDBFiles(NSString *root) {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSMutableArray *out = [NSMutableArray array];
    NSDirectoryEnumerator *en = [fm enumeratorAtPath:root];
    NSString *rel = nil;
    while ((rel = [en nextObject])) {
        NSString *low = [rel lowercaseString];
        if ([low hasSuffix:@"-wal"] || [low hasSuffix:@"-shm"] || [low hasSuffix:@"-journal"]) continue;
        if (!([low hasSuffix:@".db"] || [low hasSuffix:@".sqlite"] || [low hasSuffix:@".sqlite3"])) continue;
        [out addObject:[root stringByAppendingPathComponent:rel]];
    }
    [out sortUsingComparator:^NSComparisonResult(NSString *a, NSString *b) {
        unsigned long long sa = [[fm attributesOfItemAtPath:a error:nil][NSFileSize] unsignedLongLongValue];
        unsigned long long sb = [[fm attributesOfItemAtPath:b error:nil][NSFileSize] unsignedLongLongValue];
        if (sa != sb) return sa > sb ? NSOrderedDescending : NSOrderedAscending;
        return NSOrderedSame;
    }];
    return out;
}

static void ZUSProbeStore(void) {
    if (gZUSStoreProbed) return;
    gZUSStoreProbed = YES;
    if (!gZUSStoreSchema) gZUSStoreSchema = [NSMutableDictionary dictionary];
    @try {
        NSString *home = NSHomeDirectory();
        NSFileManager *fm = [NSFileManager defaultManager];
        NSMutableArray *cands = [NSMutableArray array];
        NSArray *roots = @[[home stringByAppendingPathComponent:@"Library"], [home stringByAppendingPathComponent:@"Documents"]];
        for (NSString *root in roots) {
            NSDirectoryEnumerator *en = [fm enumeratorAtPath:root];
            NSString *rel = nil;
            while ((rel = [en nextObject])) {
                if ([[rel pathComponents] count] > 6) { [en skipDescendants]; continue; }
                NSString *low = [rel lowercaseString];
                if ([low hasSuffix:@"-wal"] || [low hasSuffix:@"-shm"] || [low hasSuffix:@"-journal"]) continue;
                BOOL isDB = [low hasSuffix:@".db"] || [low hasSuffix:@".sqlite"] || [low hasSuffix:@".sqlite3"] || [low containsString:@"sqlite"];
                if (!isDB) continue;
                NSString *full = [root stringByAppendingPathComponent:rel];
                NSDictionary *attrs = [fm attributesOfItemAtPath:full error:nil];
                if (![[attrs fileType] isEqualToString:NSFileTypeRegular]) continue;
                unsigned long long sz = [attrs fileSize];
                if (sz == 0) continue;
                [cands addObject:@{@"path": full, @"size": @(sz)}];
            }
        }
        [cands sortUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) { return [b[@"size"] compare:a[@"size"]]; }];
        ZUSLog(@"kho tin: thấy %lu file cơ sở dữ liệu trong vùng chứa Zalo", (unsigned long)cands.count);
        int n = 0;
        for (NSDictionary *c in cands) {
            if (n++ >= 6) break;
            NSString *p = c[@"path"];
            ZUSLog(@"kho tin: file %@ (%@ bytes)", [p stringByReplacingOccurrencesOfString:home withString:@"~"], c[@"size"]);
            NSDictionary *schema = ZUSSQLiteSchema(p);
            gZUSStoreSchema[p] = schema;
            if (!schema.count) { ZUSLog(@"kho tin: %@ — không đọc được cấu trúc (mã hoá hoặc định dạng lạ)", [p lastPathComponent]); continue; }
            int tn = 0;
            for (NSString *t in schema) {
                if (tn++ >= 40) { ZUSLog(@"kho tin: ... (còn bảng nữa, cắt bớt trong log)"); break; }
                ZUSLog(@"kho tin: bảng %@ — cột: %@", t, [schema[t] componentsJoinedByString:@", "]);
            }
        }
    } @catch (NSException *e) { ZUSLog(@"kho tin: lỗi dò kho: %@", e.name); }
}

static NSString *ZUSFirstCol(NSArray *cols, NSArray *needles) {
    for (NSString *n in needles)
        for (NSString *c in cols)
            if ([[c lowercaseString] containsString:n]) return c;
    return nil;
}

static NSString *ZUSPickTable(BOOL forCalls, NSString **outPath) {
    NSString *best = nil, *bestPath = nil;
    int bestScore = 0;
    for (NSString *path in gZUSStoreSchema) {
        NSDictionary *tables = gZUSStoreSchema[path];
        for (NSString *t in tables) {
            NSArray *cols = tables[t];
            NSString *tl = [t lowercaseString];
            int score = 0;
            if (forCalls) {
                if ([tl containsString:@"call"]) score += 5;
                if (ZUSFirstCol(cols, @[@"duration"])) score += 3;
                if (ZUSFirstCol(cols, @[@"time", @"date", @"created"])) score += 2;
                if (ZUSFirstCol(cols, @[@"type"])) score += 1;
                if ([tl containsString:@"message"] || [tl containsString:@"msg"]) score -= 4;
            } else {
                if ([tl containsString:@"message"] || [tl containsString:@"msg"]) score += 4;
                if (ZUSFirstCol(cols, @[@"content", @"text", @"message", @"msg"])) score += 3;
                if (ZUSFirstCol(cols, @[@"time", @"date", @"created", @"timestamp"])) score += 2;
                if (ZUSFirstCol(cols, @[@"thread", @"conversation", @"chat"])) score += 2;
                if ([tl containsString:@"call"]) score -= 4;
            }
            if (score > bestScore) { bestScore = score; best = t; bestPath = path; }
        }
    }
    if (bestScore < 5 || !best) return nil;
    if (outPath) *outPath = bestPath;
    ZUSLog(@"kho tin: chọn bảng %@ trong %@ (điểm %d, cho %@)", best, [bestPath lastPathComponent], bestScore, forCalls ? @"cuộc gọi" : @"tin nhắn");
    return best;
}

static NSArray *ZUSSQLiteExport(NSString *dbPath, NSString *table, NSArray *cols, NSString *orderCol, int limit) {
    NSString *tmp = [NSTemporaryDirectory() stringByAppendingPathComponent:
        [NSString stringWithFormat:@"zusexp-%ld-%@", (long)[[NSDate date] timeIntervalSince1970], [dbPath lastPathComponent]]];
    NSFileManager *fm = [NSFileManager defaultManager];
    [fm copyItemAtPath:dbPath toPath:tmp error:nil];
    [fm copyItemAtPath:[dbPath stringByAppendingString:@"-wal"] toPath:[tmp stringByAppendingString:@"-wal"] error:nil];
    [fm copyItemAtPath:[dbPath stringByAppendingString:@"-shm"] toPath:[tmp stringByAppendingString:@"-shm"] error:nil];
    sqlite3 *db = NULL;
    NSMutableArray *rows = [NSMutableArray array];
    if (sqlite3_open_v2([tmp fileSystemRepresentation], &db, SQLITE_OPEN_READONLY, NULL) == SQLITE_OK) {
        NSMutableString *q = [NSMutableString stringWithString:@"SELECT "];
        for (NSUInteger i = 0; i < cols.count; i++)
            [q appendFormat:@"%@%@", i ? @", " : @"", ZUSQuoteIdent(cols[i])];
        [q appendFormat:@" FROM %@", ZUSQuoteIdent(table)];
        if (orderCol) [q appendFormat:@" ORDER BY %@ DESC", ZUSQuoteIdent(orderCol)];
        [q appendFormat:@" LIMIT %d", limit];
        sqlite3_stmt *st = NULL;
        if (sqlite3_prepare_v2(db, [q UTF8String], -1, &st, NULL) == SQLITE_OK) {
            while (sqlite3_step(st) == SQLITE_ROW) {
                NSMutableDictionary *row = [NSMutableDictionary dictionary];
                for (NSUInteger i = 0; i < cols.count; i++) {
                    int ty = sqlite3_column_type(st, (int)i);
                    id v = @"";
                    if (ty == SQLITE_TEXT) { const unsigned char *tx = sqlite3_column_text(st, (int)i); v = tx ? ([NSString stringWithUTF8String:(const char *)tx] ?: @"") : @""; }
                    else if (ty == SQLITE_INTEGER) v = @(sqlite3_column_int64(st, (int)i));
                    else if (ty == SQLITE_FLOAT) v = @(sqlite3_column_double(st, (int)i));
                    else if (ty == SQLITE_BLOB) v = [NSString stringWithFormat:@"<blob %d bytes>", sqlite3_column_bytes(st, (int)i)];
                    row[cols[i]] = v;
                }
                [rows addObject:row];
            }
            sqlite3_finalize(st);
        } else {
            ZUSLog(@"kho tin: SELECT lỗi trên bảng %@: %s", table, sqlite3_errmsg(db));
        }
        sqlite3_close(db);
    }
    [fm removeItemAtPath:tmp error:nil];
    [fm removeItemAtPath:[tmp stringByAppendingString:@"-wal"] error:nil];
    [fm removeItemAtPath:[tmp stringByAppendingString:@"-shm"] error:nil];
    return rows;
}

static NSString *ZUSFormatEpoch(id v) {
    if (![v isKindOfClass:[NSNumber class]]) return [v description] ?: @"";
    double d = [v doubleValue];
    if (d > 1e12) d /= 1000.0;
    if (d < 1e9 || d > 4e9) return [v description];
    static NSDateFormatter *f = nil;
    if (!f) { f = [[NSDateFormatter alloc] init]; f.dateFormat = @"yyyy-MM-dd HH:mm"; }
    return [f stringFromDate:[NSDate dateWithTimeIntervalSince1970:d]];
}

static NSString *ZUSBackupMessagesLegacy(void);
// 1.3.1: log 1.3.0 cho thay kho tin that la cac file chat_dbs/<uid>/*.db,
// moi file mot doan chat, bang ChatContent doc duoc. Ban 1.3.0 chon bang
// theo diem nen trung bang chi muc tim kiem FTS. V2 duyet thang chat_dbs,
// file nao co ChatContent thi xuat, gop tat ca vao mot bo sao luu.
static NSString *ZUSBackupMessages(void) {
    NSString *chatDir = [NSHomeDirectory() stringByAppendingPathComponent:@"Documents/chat_dbs"];
    NSArray *files = ZUSEnumerateDBFiles(chatDir);
    NSMutableArray *allRows = [NSMutableArray array];
    int usedFiles = 0, unreadable = 0;
    for (NSString *path in files) {
        if (allRows.count >= 60000 || usedFiles >= 40) break;
        NSArray *names = ZUSSQLiteTableNames(path);
        if (!names) { unreadable++; continue; }
        if (![names containsObject:@"ChatContent"]) continue;
        NSDictionary *schema = ZUSSQLiteSchema(path);
        NSArray *colsAll = schema[@"ChatContent"];
        NSArray *want = @[@"SenderId", @"CliMsgId", @"GlbMsgId", @"MsgStatus", @"MsgType", @"TimeStamp", @"MsgContent", @"LocalPath", @"SeqId"];
        NSMutableArray *cols = [NSMutableArray array];
        for (NSString *c in want) if ([colsAll containsObject:c]) [cols addObject:c];
        if (![cols containsObject:@"MsgContent"]) continue;
        NSArray *rows = ZUSSQLiteExport(path, @"ChatContent", cols, [cols containsObject:@"TimeStamp"] ? @"TimeStamp" : nil, 5000);
        NSString *tag = [path lastPathComponent];
        for (NSDictionary *r in rows) {
            NSMutableDictionary *m = [r mutableCopy];
            m[@"_db"] = tag;
            [allRows addObject:m];
        }
        usedFiles++;
        ZUSLog(@"sao lưu tin nhắn: %@ — %lu dòng ChatContent", tag, (unsigned long)rows.count);
    }
    if (!allRows.count) {
        ZUSLog(@"sao lưu tin nhắn: không đọc được ChatContent ở file nào (%lu file trong chat_dbs, %d file không mở được) — quay về cách chọn bảng của 1.3.0", (unsigned long)files.count, unreadable);
        return ZUSBackupMessagesLegacy();
    }
    NSString *docs = ZUSDocsPath();
    NSDateFormatter *bf = [[NSDateFormatter alloc] init];
    bf.dateFormat = @"yyyyMMdd-HHmmss";
    NSString *base = [NSString stringWithFormat:@"ZUS-Messages-%@", [bf stringFromDate:[NSDate date]]];
    NSString *jsonPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".json"]];
    NSString *txtPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".txt"]];
    NSData *json = [NSJSONSerialization dataWithJSONObject:allRows options:NSJSONWritingPrettyPrinted error:nil];
    [json writeToFile:jsonPath atomically:YES];
    NSMutableString *txt = [NSMutableString string];
    for (NSDictionary *r in allRows) {
        NSString *when = ZUSFormatEpoch(r[@"TimeStamp"]);
        NSString *sender = [r[@"SenderId"] description] ?: @"";
        NSString *content = [r[@"MsgContent"] description] ?: @"";
        if (content.length > 400) content = [[content substringToIndex:400] stringByAppendingString:@"…"];
        [txt appendFormat:@"[%@] (%@) %@: %@\n", when, r[@"_db"], sender, content.length ? content : @"(tin media/loại khác)"];
    }
    [txt writeToFile:txtPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    gZUSLastMsgFiles = @[jsonPath, txtPath];
    ZUSLog(@"sao lưu tin nhắn: tổng %lu dòng từ %d đoạn chat (ChatContent) -> %@", (unsigned long)allRows.count, usedFiles, jsonPath);
    return [NSString stringWithFormat:@"Đã sao lưu %lu tin nhắn từ %d đoạn chat (bảng ChatContent).\n\nFile trong Documents của Zalo:\n%@\n%@", (unsigned long)allRows.count, usedFiles, jsonPath, txtPath];
}

static NSString *ZUSBackupMessagesLegacy(void) {
    ZUSProbeStore();
    NSString *path = nil;
    NSString *table = ZUSPickTable(NO, &path);
    if (!table) return @"Chưa nhận diện được bảng tin nhắn trong kho dữ liệu của Zalo.\n\nCấu trúc kho đã được ghi vào ZUS.log — anh gửi file log cho em, vòng sau em chốt đúng bảng và cột để đọc.";
    NSArray *cols = gZUSStoreSchema[path][table];
    NSString *timeCol = ZUSFirstCol(cols, @[@"created", @"time", @"date", @"timestamp", @"ts"]);
    NSArray *rows = ZUSSQLiteExport(path, table, cols, timeCol, 20000);
    if (!rows.count) return [NSString stringWithFormat:@"Đã thấy bảng %@ nhưng đọc ra 0 dòng. Chi tiết đã ghi vào ZUS.log.", table];
    NSString *docs = ZUSDocsPath();
    NSDateFormatter *bf = [[NSDateFormatter alloc] init];
    bf.dateFormat = @"yyyyMMdd-HHmmss";
    NSString *base = [NSString stringWithFormat:@"ZUS-Messages-%@", [bf stringFromDate:[NSDate date]]];
    NSString *jsonPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".json"]];
    NSString *txtPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".txt"]];
    NSData *json = [NSJSONSerialization dataWithJSONObject:rows options:NSJSONWritingPrettyPrinted error:nil];
    [json writeToFile:jsonPath atomically:YES];
    NSString *textCol = ZUSFirstCol(cols, @[@"content", @"text", @"message", @"msg", @"body"]);
    NSString *threadCol = ZUSFirstCol(cols, @[@"thread", @"conversation", @"chat"]);
    NSMutableString *txt = [NSMutableString string];
    for (NSDictionary *r in rows) {
        NSString *when = timeCol ? ZUSFormatEpoch(r[timeCol]) : @"";
        NSString *th = threadCol ? [r[threadCol] description] : @"";
        NSString *tx = textCol ? [r[textCol] description] : @"";
        [txt appendFormat:@"[%@] (%@) %@\n", when, th, tx.length ? tx : @"(tin media/loại khác)"];
    }
    [txt writeToFile:txtPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    gZUSLastMsgFiles = @[jsonPath, txtPath];
    ZUSLog(@"sao lưu tin nhắn: %lu dòng từ %@.%@ -> %@", (unsigned long)rows.count, [path lastPathComponent], table, jsonPath);
    return [NSString stringWithFormat:@"Đã sao lưu %lu tin nhắn (bảng %@).\n\nFile trong Documents của Zalo:\n%@\n%@", (unsigned long)rows.count, table, jsonPath, txtPath];
}

static NSString *ZUSBackupCalls(void) {
    // 1.3.0 that bai vi chi do 6 file lon nhat. V2 ra TEN BANG tren moi
    // file db trong container (mo file goc chi-doc, khong sao chep nen
    // nhanh), tim bang co ten chua "call"; thay thi moi sao chep de xuat.
    NSString *home = NSHomeDirectory();
    NSMutableArray *files = [NSMutableArray array];
    for (NSString *root in @[[home stringByAppendingPathComponent:@"Library"], [home stringByAppendingPathComponent:@"Documents"]])
        [files addObjectsFromArray:ZUSEnumerateDBFiles(root)];
    NSMutableArray *cands = [NSMutableArray array];
    int scanned = 0, unreadable = 0, skippedDup = 0;
    for (NSString *path in files) {
        if ([path containsString:@"/CloudDB/"]) { skippedDup++; continue; }
        NSArray *names = ZUSSQLiteTableNames(path);
        if (!names) { unreadable++; continue; }
        scanned++;
        for (NSString *t in names) {
            if ([[t lowercaseString] containsString:@"call"]) {
                [cands addObject:@{@"path": path, @"table": t}];
                ZUSLog(@"cuộc gọi: ứng viên bảng %@ trong %@", t, [path lastPathComponent]);
            }
        }
        if (scanned % 200 == 0) ZUSLog(@"cuộc gọi: đã rà %d file...", scanned);
    }
    ZUSLog(@"cuộc gọi: rà xong %d file (%d không mở được, bỏ qua %d file bản sao đám mây), %lu bảng ứng viên", scanned, unreadable, skippedDup, (unsigned long)cands.count);
    if (!cands.count) return @"Vẫn chưa thấy bảng lịch sử cuộc gọi: đã rà toàn bộ kho dữ liệu của Zalo, không có bảng nào tên chứa 'call'.\n\nChi tiết lượt rà đã ghi vào ZUS.log — anh gửi log cho em để vòng sau dò theo hướng khác (có thể lịch sử cuộc gọi không lưu trong sqlite).";
    NSDictionary *pick = cands[0];
    NSString *path = pick[@"path"];
    NSString *table = pick[@"table"];
    NSDictionary *schema = ZUSSQLiteSchema(path);
    NSArray *cols = schema[table];
    if (!cols.count) return [NSString stringWithFormat:@"Thấy bảng %@ trong %@ nhưng không đọc được cột. Chi tiết đã ghi vào ZUS.log.", table, [path lastPathComponent]];
    NSString *timeCol = ZUSFirstCol(cols, @[@"created", @"time", @"date", @"timestamp", @"ts"]);
    NSArray *rows = ZUSSQLiteExport(path, table, cols, timeCol, 20000);
    if (!rows.count) return [NSString stringWithFormat:@"Đã thấy bảng %@ nhưng đọc ra 0 dòng. Chi tiết đã ghi vào ZUS.log.", table];
    NSString *docs = ZUSDocsPath();
    NSDateFormatter *bf = [[NSDateFormatter alloc] init];
    bf.dateFormat = @"yyyyMMdd-HHmmss";
    NSString *base = [NSString stringWithFormat:@"ZUS-Calls-%@", [bf stringFromDate:[NSDate date]]];
    NSString *jsonPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".json"]];
    NSString *csvPath = [docs stringByAppendingPathComponent:[base stringByAppendingString:@".csv"]];
    NSData *json = [NSJSONSerialization dataWithJSONObject:rows options:NSJSONWritingPrettyPrinted error:nil];
    [json writeToFile:jsonPath atomically:YES];
    NSMutableString *csv = [NSMutableString string];
    [csv appendString:[[cols componentsJoinedByString:@","] stringByAppendingString:@"\n"]];
    for (NSDictionary *r in rows) {
        NSMutableArray *vals = [NSMutableArray array];
        for (NSString *c in cols) [vals addObject:ZUSCSVEscape([r[c] description] ?: @"")];
        [csv appendString:[[vals componentsJoinedByString:@","] stringByAppendingString:@"\n"]];
    }
    [csv writeToFile:csvPath atomically:YES encoding:NSUTF8StringEncoding error:nil];
    gZUSLastCallFiles = @[jsonPath, csvPath];
    ZUSLog(@"sao lưu cuộc gọi: %lu dòng từ %@.%@ -> %@", (unsigned long)rows.count, [path lastPathComponent], table, jsonPath);
    return [NSString stringWithFormat:@"Đã sao lưu %lu dòng lịch sử cuộc gọi (bảng %@).\n\nFile trong Documents của Zalo:\n%@\n%@", (unsigned long)rows.count, table, jsonPath, csvPath];
}
static NSString *ZUSBackupAll(void) {
    NSString *docs = ZUSDocsPath();
    NSDateFormatter *bf = [[NSDateFormatter alloc] init];
    bf.dateFormat = @"yyyyMMdd-HHmmss";
    NSString *folder = [docs stringByAppendingPathComponent:[NSString stringWithFormat:@"ZUS-Backup-%@", [bf stringFromDate:[NSDate date]]]];
    NSFileManager *fm = [NSFileManager defaultManager];
    [fm createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:nil];
    NSMutableArray *notes = [NSMutableArray array];
    NSMutableArray *made = [NSMutableArray array];
    void (^grab)(NSArray *) = ^(NSArray *files) {
        for (NSString *f in files) {
            NSString *d = [folder stringByAppendingPathComponent:[f lastPathComponent]];
            if ([fm copyItemAtPath:f toPath:d error:nil]) [made addObject:d];
        }
    };
    gZUSLastBackupFiles = nil;
    ZUSBackupContacts();
    if (gZUSLastBackupFiles.count) { grab(gZUSLastBackupFiles); [notes addObject:@"Danh bạ: xong"]; }
    else [notes addObject:@"Danh bạ: chưa lấy được"];
    gZUSLastMsgFiles = nil;
    ZUSBackupMessages();
    if (gZUSLastMsgFiles.count) { grab(gZUSLastMsgFiles); [notes addObject:@"Tin nhắn: xong"]; }
    else [notes addObject:@"Tin nhắn: chưa đọc được kho"];
    gZUSLastCallFiles = nil;
    ZUSBackupCalls();
    if (gZUSLastCallFiles.count) { grab(gZUSLastCallFiles); [notes addObject:@"Cuộc gọi: xong"]; }
    else [notes addObject:@"Cuộc gọi: chưa đọc được kho"];
    NSString *prof = ZUSExportProfile();
    if (prof) { grab(@[prof]); [notes addObject:@"Hồ sơ ZUS: xong"]; }
    NSString *manifest = [NSString stringWithFormat:@"ZUS — Backup toàn bộ dữ liệu\nNgày: %@\n\n%@\n", [NSDate description], [notes componentsJoinedByString:@"\n"]];
    NSString *mf = [folder stringByAppendingPathComponent:@"manifest.txt"];
    [manifest writeToFile:mf atomically:YES encoding:NSUTF8StringEncoding error:nil];
    [made addObject:mf];
    gZUSLastAllFiles = made;
    ZUSLog(@"backup toàn bộ: %@ — %@", folder, [notes componentsJoinedByString:@"; "]);
    return [NSString stringWithFormat:@"Đã backup toàn bộ vào thư mục:\n%@\n\n%@", folder, [notes componentsJoinedByString:@"\n"]];
}

// ----- Hồ sơ ZUS: xuất/nhập toàn bộ công tắc -----
static NSArray *ZUSAllPrefKeys(void) {
    return @[ZUS_KEY_ENABLED, ZUS_KEY_UNSEEN, ZUS_KEY_DELIVERED, ZUS_KEY_TYPING, ZUS_KEY_ANTIRECALL,
             ZUS_KEY_AWAKE, ZUS_KEY_INAPP, ZUS_KEY_DEBUG, ZUS_KEY_STORYDL, ZUS_KEY_SHIELD,
             ZUS_KEY_LONGTAB, ZUS_KEY_SCHED, ZUS_KEY_LINKWARN, ZUS_KEY_ADBLOCK,
             ZUS_KEY_HIDETABDISC, ZUS_KEY_HIDETABTIME, ZUS_KEY_CONFIRMCALL, ZUS_KEY_PHOTOORIG, ZUS_KEY_MOREEMOJI,
             ZUS_KEY_SENDLOCK, ZUS_KEY_BLUR, ZUS_KEY_COUNTDOWN, ZUS_KEY_CDSECONDS, ZUS_KEY_BLURUIDS, ZUS_KEY_CDPENDING,
             ZUS_KEY_UPDCHECK, ZUS_KEY_UPDLAST, ZUS_KEY_UPDSNOOZE, ZUS_KEY_UPDCACHE,
             ZUS_KEY_REWRITE, ZUS_KEY_VOICEPACK, ZUS_KEY_ANON, ZUS_KEY_AIREPLY];
}

static NSString *ZUSExportProfile(void) {
    NSMutableDictionary *prof = [NSMutableDictionary dictionary];
    for (NSString *k in ZUSAllPrefKeys()) prof[k] = @(ZUSReadBool(k, NO));
    prof[@"_app"] = @"ZUS";
    prof[@"_version"] = @"1.4.61";
    NSData *json = [NSJSONSerialization dataWithJSONObject:prof options:NSJSONWritingPrettyPrinted error:nil];
    NSString *path = [ZUSDocsPath() stringByAppendingPathComponent:@"ZUS-Profile.json"];
    return [json writeToFile:path atomically:YES] ? path : nil;
}

static NSString *ZUSImportProfile(void) {
    NSString *path = [ZUSDocsPath() stringByAppendingPathComponent:@"ZUS-Profile.json"];
    NSData *data = [NSData dataWithContentsOfFile:path];
    if (!data) return @"Chưa có file ZUS-Profile.json trong Documents của Zalo. Hãy 'Xuất hồ sơ ZUS' trước, hoặc chép file hồ sơ vào đó.";
    NSDictionary *prof = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if (![prof isKindOfClass:[NSDictionary class]]) return @"File hồ sơ không đọc được (không phải JSON hợp lệ).";
    int applied = 0;
    for (NSString *k in ZUSAllPrefKeys()) {
        id v = prof[k];
        if ([v isKindOfClass:[NSNumber class]]) { ZUSSetPrefBool(k, [v boolValue]); applied++; }
    }
    ZUSLoadPrefs();
    ZUSApplyAwake();
    return [NSString stringWithFormat:@"Đã nhập hồ sơ: áp dụng %d công tắc.", applied];
}

// ---------------- Cửa cài đặt ngay trong Zalo ----------------
// Lớp giao diện viết riêng của tweak (không dùng class nào của Zalo ngoài
// BaseChatTVC làm điểm bám): nút tròn "ZUS" ở góc màn hình chat mở bảng công
// tắc dưới đây. Bảng ghi cùng kho prefs + phát cùng thông báo Darwin như
// trang Cài đặt của máy, nên gạt trong Zalo là tweak ăn ngay. Toàn bộ phần
// này tách rời khỏi machinery chặn: lỗi ở đây thì tối đa là mất nút.

static id ZUSDiagRead(NSString *key) {
    CFPropertyListRef v = CFPreferencesCopyAppValue((__bridge CFStringRef)key, (__bridge CFStringRef)ZUS_DOMAIN);
    return (__bridge_transfer id)v;
}

// ---------------- 1.1.5: giao diện bảng ZUS — 4 tab + nhuộm màu ----------------
// Màu lấy từ cài đặt: 4 bộ sẵn (Tối / Sáng / Xanh Zalo / Tự chọn). Tự chọn
// thì từng phần (nền, thanh, chữ, điểm nhấn) một màu riêng, lưu dạng hex
// trong cùng kho prefs. Trang Cài đặt của máy là giao diện hệ thống nên
// không nhuộm được — màu chỉ áp cho bảng trong Zalo và nút mở bảng.
static UIColor *ZUSColorFromHex(NSString *hex, UIColor *fallback) {
    if (![hex isKindOfClass:[NSString class]] || hex.length < 7) return fallback;
    unsigned v = 0;
    [[NSScanner scannerWithString:[hex substringFromIndex:1]] scanHexInt:&v];
    return [UIColor colorWithRed:((v >> 16) & 0xFF) / 255.0 green:((v >> 8) & 0xFF) / 255.0 blue:(v & 0xFF) / 255.0 alpha:1.0];
}

static NSString *ZUSHexFromColor(UIColor *c) {
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [c getRed:&r green:&g blue:&b alpha:&a];
    return [NSString stringWithFormat:@"#%02X%02X%02X", (int)(r * 255), (int)(g * 255), (int)(b * 255)];
}

static UIColor *ZUSBlendColor(UIColor *a, UIColor *b, CGFloat frac) {
    CGFloat r1 = 0, g1 = 0, b1 = 0, a1 = 0, r2 = 0, g2 = 0, b2 = 0, a2 = 0;
    [a getRed:&r1 green:&g1 blue:&b1 alpha:&a1];
    [b getRed:&r2 green:&g2 blue:&b2 alpha:&a2];
    return [UIColor colorWithRed:r1 + (r2 - r1) * frac green:g1 + (g2 - g1) * frac blue:b1 + (b2 - b1) * frac alpha:1.0];
}


// 1.4.9: dữ liệu 24 bộ màu theo con giáp (preset 4–15) và cung hoàng
// đạo (preset 16–27) — đúng bản minh hoạ anh duyệt 2026-11-28: mỗi
// bộ một bộ 4 màu riêng (nền/thanh/chữ/nhấn) và một biểu tượng
// riêng, không bộ nào trùng bộ nào. Bộ TỐI dùng thẻ kính mờ
// (surface = trắng alpha 0.30 — đặc hơn Cinematic từ 1.4.10),
// bộ SÁNG dùng thẻ trắng (như bộ Sáng). Con giáp theo bản
// Việt Nam (Mão = Mèo,
// Mùi = Dê); cung hoàng đạo kèm khoảng ngày phổ thông.
static NSDictionary *ZUSZodiacInfo(int preset) {
    static NSArray *infos = nil;
    if (!infos) infos = @[
        @{@"name": @"Tý — Chuột", @"sym": @"鼠", @"bg": @"#1E2640", @"bar": @"#2C3658", @"text": @"#FFFFFF", @"accent": @"#A0B4DC", @"light": @NO},
        @{@"name": @"Sửu — Trâu", @"sym": @"牛", @"bg": @"#3E2C1E", @"bar": @"#543E2A", @"text": @"#FFFFFF", @"accent": @"#E8C996", @"light": @NO},
        @{@"name": @"Dần — Hổ", @"sym": @"虎", @"bg": @"#121010", @"bar": @"#221E1A", @"text": @"#FFFFFF", @"accent": @"#F08228", @"light": @NO},
        @{@"name": @"Mão — Mèo", @"sym": @"貓", @"bg": @"#FAE4EC", @"bar": @"#FCF0F5", @"text": @"#4A2C34", @"accent": @"#E66E96", @"light": @YES},
        @{@"name": @"Thìn — Rồng", @"sym": @"龍", @"bg": @"#601014", @"bar": @"#801A1E", @"text": @"#FFFFFF", @"accent": @"#F5C542", @"light": @NO},
        @{@"name": @"Tỵ — Rắn", @"sym": @"蛇", @"bg": @"#0A3A2C", @"bar": @"#10543E", @"text": @"#FFFFFF", @"accent": @"#8CE6BE", @"light": @NO},
        @{@"name": @"Ngọ — Ngựa", @"sym": @"馬", @"bg": @"#4A1220", @"bar": @"#661C2E", @"text": @"#FFFFFF", @"accent": @"#FFB054", @"light": @NO},
        @{@"name": @"Mùi — Dê", @"sym": @"羊", @"bg": @"#E0F6EE", @"bar": @"#F0FCF7", @"text": @"#143C30", @"accent": @"#1EAA8C", @"light": @YES},
        @{@"name": @"Thân — Khỉ", @"sym": @"猴", @"bg": @"#4A3414", @"bar": @"#66481E", @"text": @"#FFFFFF", @"accent": @"#FAD650", @"light": @NO},
        @{@"name": @"Dậu — Gà", @"sym": @"雞", @"bg": @"#2E1C40", @"bar": @"#422A5A", @"text": @"#FFFFFF", @"accent": @"#FF9650", @"light": @NO},
        @{@"name": @"Tuất — Chó", @"sym": @"狗", @"bg": @"#2C3620", @"bar": @"#3E4C2E", @"text": @"#FFFFFF", @"accent": @"#ECDCB4", @"light": @NO},
        @{@"name": @"Hợi — Heo", @"sym": @"豬", @"bg": @"#FDE8E0", @"bar": @"#FEF4F0", @"text": @"#603428", @"accent": @"#FA8278", @"light": @YES},
        @{@"name": @"Bạch Dương", @"sym": @"♈", @"sub": @"21/3 – 19/4", @"bg": @"#461410", @"bar": @"#601E18", @"text": @"#FFFFFF", @"accent": @"#FF543C", @"light": @NO},
        @{@"name": @"Kim Ngưu", @"sym": @"♉", @"sub": @"20/4 – 20/5", @"bg": @"#183624", @"bar": @"#224C32", @"text": @"#FFFFFF", @"accent": @"#82D282", @"light": @NO},
        @{@"name": @"Song Tử", @"sym": @"♊", @"sub": @"21/5 – 20/6", @"bg": @"#54400A", @"bar": @"#705812", @"text": @"#FFFFFF", @"accent": @"#FFD640", @"light": @NO},
        @{@"name": @"Cự Giải", @"sym": @"♋", @"sub": @"21/6 – 22/7", @"bg": @"#102C4A", @"bar": @"#183E66", @"text": @"#FFFFFF", @"accent": @"#BECDE6", @"light": @NO},
        @{@"name": @"Sư Tử", @"sym": @"♌", @"sub": @"23/7 – 22/8", @"bg": @"#402808", @"bar": @"#5A3A0E", @"text": @"#FFFFFF", @"accent": @"#FFB428", @"light": @NO},
        @{@"name": @"Xử Nữ", @"sym": @"♍", @"sub": @"23/8 – 22/9", @"bg": @"#34381E", @"bar": @"#484E2C", @"text": @"#FFFFFF", @"accent": @"#B4C88C", @"light": @NO},
        @{@"name": @"Thiên Bình", @"sym": @"♎", @"sub": @"23/9 – 22/10", @"bg": @"#FAE6F0", @"bar": @"#FDF4F9", @"text": @"#502846", @"accent": @"#F082B4", @"light": @YES},
        @{@"name": @"Thiên Yết", @"sym": @"♏", @"sub": @"23/10 – 21/11", @"bg": @"#280A1A", @"bar": @"#3C1028", @"text": @"#FFFFFF", @"accent": @"#E63C6E", @"light": @NO},
        @{@"name": @"Nhân Mã", @"sym": @"♐", @"sub": @"22/11 – 21/12", @"bg": @"#2C1A54", @"bar": @"#3E2672", @"text": @"#FFFFFF", @"accent": @"#AA82FF", @"light": @NO},
        @{@"name": @"Ma Kết", @"sym": @"♑", @"sub": @"22/12 – 19/1", @"bg": @"#2C2E32", @"bar": @"#3E4046", @"text": @"#FFFFFF", @"accent": @"#A0AFC3", @"light": @NO},
        @{@"name": @"Bảo Bình", @"sym": @"♒", @"sub": @"20/1 – 18/2", @"bg": @"#083440", @"bar": @"#0C4A5A", @"text": @"#FFFFFF", @"accent": @"#3CDCFF", @"light": @NO},
        @{@"name": @"Song Ngư", @"sym": @"♓", @"sub": @"19/2 – 20/3", @"bg": @"#1E1E4A", @"bar": @"#2C2C66", @"text": @"#FFFFFF", @"accent": @"#B4A0FF", @"light": @NO},
    ];
    int i = preset - 4;
    return (i >= 0 && i < (int)infos.count) ? infos[(NSUInteger)i] : nil;
}

// 1.4.9: hình nối sao (stick figure) của 12 chòm sao hoàng đạo —
// vẽ theo các sao chính, đúng hình chòm thật (toạ độ chuẩn hoá
// 0..1, y hướng xuống theo màn hình). "big" = sao sáng của chòm.
static NSDictionary *ZUSConstellation(int preset) {
    static NSDictionary *all = nil;
    if (!all) {
        all = @{
            @16: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.280, 0.400)], [NSValue valueWithCGPoint:CGPointMake(0.440, 0.330)], [NSValue valueWithCGPoint:CGPointMake(0.630, 0.420)], [NSValue valueWithCGPoint:CGPointMake(0.740, 0.330)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3]], @"big": @[@2]},
            @17: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.580, 0.580)], [NSValue valueWithCGPoint:CGPointMake(0.480, 0.480)], [NSValue valueWithCGPoint:CGPointMake(0.400, 0.390)], [NSValue valueWithCGPoint:CGPointMake(0.300, 0.200)], [NSValue valueWithCGPoint:CGPointMake(0.640, 0.420)], [NSValue valueWithCGPoint:CGPointMake(0.740, 0.300)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@0, @4], @[@4, @5]], @"big": @[@0]},
            @18: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.360, 0.140)], [NSValue valueWithCGPoint:CGPointMake(0.345, 0.260)], [NSValue valueWithCGPoint:CGPointMake(0.330, 0.380)], [NSValue valueWithCGPoint:CGPointMake(0.320, 0.500)], [NSValue valueWithCGPoint:CGPointMake(0.315, 0.620)], [NSValue valueWithCGPoint:CGPointMake(0.550, 0.170)], [NSValue valueWithCGPoint:CGPointMake(0.535, 0.290)], [NSValue valueWithCGPoint:CGPointMake(0.525, 0.410)], [NSValue valueWithCGPoint:CGPointMake(0.515, 0.530)], [NSValue valueWithCGPoint:CGPointMake(0.505, 0.650)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@3, @4], @[@5, @6], @[@6, @7], @[@7, @8], @[@8, @9], @[@0, @5]], @"big": @[@0, @5]},
            @19: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.500, 0.220)], [NSValue valueWithCGPoint:CGPointMake(0.520, 0.400)], [NSValue valueWithCGPoint:CGPointMake(0.350, 0.640)], [NSValue valueWithCGPoint:CGPointMake(0.580, 0.500)], [NSValue valueWithCGPoint:CGPointMake(0.630, 0.600)]], @"lines": @[@[@0, @1], @[@1, @2], @[@1, @3], @[@3, @4]], @"big": @[@1]},
            @20: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.280, 0.600)], [NSValue valueWithCGPoint:CGPointMake(0.315, 0.470)], [NSValue valueWithCGPoint:CGPointMake(0.360, 0.330)], [NSValue valueWithCGPoint:CGPointMake(0.420, 0.250)], [NSValue valueWithCGPoint:CGPointMake(0.490, 0.190)], [NSValue valueWithCGPoint:CGPointMake(0.570, 0.150)], [NSValue valueWithCGPoint:CGPointMake(0.560, 0.460)], [NSValue valueWithCGPoint:CGPointMake(0.740, 0.560)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@3, @4], @[@4, @5], @[@0, @6], @[@6, @7]], @"big": @[@0]},
            @21: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.660, 0.160)], [NSValue valueWithCGPoint:CGPointMake(0.550, 0.260)], [NSValue valueWithCGPoint:CGPointMake(0.490, 0.380)], [NSValue valueWithCGPoint:CGPointMake(0.420, 0.500)], [NSValue valueWithCGPoint:CGPointMake(0.280, 0.720)], [NSValue valueWithCGPoint:CGPointMake(0.520, 0.560)], [NSValue valueWithCGPoint:CGPointMake(0.600, 0.660)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@3, @4], @[@3, @5], @[@5, @6]], @"big": @[@4]},
            @22: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.500, 0.180)], [NSValue valueWithCGPoint:CGPointMake(0.280, 0.480)], [NSValue valueWithCGPoint:CGPointMake(0.720, 0.480)], [NSValue valueWithCGPoint:CGPointMake(0.500, 0.400)]], @"lines": @[@[@1, @3], @[@3, @2], @[@3, @0]], @"big": @[@0]},
            @23: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.200, 0.160)], [NSValue valueWithCGPoint:CGPointMake(0.155, 0.235)], [NSValue valueWithCGPoint:CGPointMake(0.185, 0.315)], [NSValue valueWithCGPoint:CGPointMake(0.260, 0.400)], [NSValue valueWithCGPoint:CGPointMake(0.335, 0.475)], [NSValue valueWithCGPoint:CGPointMake(0.400, 0.575)], [NSValue valueWithCGPoint:CGPointMake(0.465, 0.665)], [NSValue valueWithCGPoint:CGPointMake(0.535, 0.735)], [NSValue valueWithCGPoint:CGPointMake(0.615, 0.755)], [NSValue valueWithCGPoint:CGPointMake(0.685, 0.705)], [NSValue valueWithCGPoint:CGPointMake(0.725, 0.625)], [NSValue valueWithCGPoint:CGPointMake(0.735, 0.545)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@3, @4], @[@4, @5], @[@5, @6], @[@6, @7], @[@7, @8], @[@8, @9], @[@9, @10], @[@10, @11]], @"big": @[@4]},
            @24: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.360, 0.500)], [NSValue valueWithCGPoint:CGPointMake(0.500, 0.420)], [NSValue valueWithCGPoint:CGPointMake(0.570, 0.530)], [NSValue valueWithCGPoint:CGPointMake(0.450, 0.630)], [NSValue valueWithCGPoint:CGPointMake(0.240, 0.400)], [NSValue valueWithCGPoint:CGPointMake(0.680, 0.460)], [NSValue valueWithCGPoint:CGPointMake(0.490, 0.300)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@3, @0], @[@0, @4], @[@2, @5], @[@1, @6]], @"big": @[@1]},
            @25: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.240, 0.260)], [NSValue valueWithCGPoint:CGPointMake(0.360, 0.360)], [NSValue valueWithCGPoint:CGPointMake(0.480, 0.470)], [NSValue valueWithCGPoint:CGPointMake(0.620, 0.400)], [NSValue valueWithCGPoint:CGPointMake(0.760, 0.300)], [NSValue valueWithCGPoint:CGPointMake(0.700, 0.470)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@3, @4], @[@3, @5]], @"big": @[@4]},
            @26: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.280, 0.220)], [NSValue valueWithCGPoint:CGPointMake(0.440, 0.270)], [NSValue valueWithCGPoint:CGPointMake(0.550, 0.210)], [NSValue valueWithCGPoint:CGPointMake(0.600, 0.360)], [NSValue valueWithCGPoint:CGPointMake(0.560, 0.460)], [NSValue valueWithCGPoint:CGPointMake(0.650, 0.540)], [NSValue valueWithCGPoint:CGPointMake(0.580, 0.630)], [NSValue valueWithCGPoint:CGPointMake(0.670, 0.720)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@3, @4], @[@4, @5], @[@5, @6], @[@6, @7]], @"big": @[@1]},
            @27: @{@"pts": @[[NSValue valueWithCGPoint:CGPointMake(0.320, 0.740)], [NSValue valueWithCGPoint:CGPointMake(0.290, 0.600)], [NSValue valueWithCGPoint:CGPointMake(0.260, 0.460)], [NSValue valueWithCGPoint:CGPointMake(0.235, 0.330)], [NSValue valueWithCGPoint:CGPointMake(0.230, 0.240)], [NSValue valueWithCGPoint:CGPointMake(0.440, 0.660)], [NSValue valueWithCGPoint:CGPointMake(0.560, 0.560)], [NSValue valueWithCGPoint:CGPointMake(0.660, 0.440)], [NSValue valueWithCGPoint:CGPointMake(0.720, 0.320)], [NSValue valueWithCGPoint:CGPointMake(0.740, 0.250)]], @"lines": @[@[@0, @1], @[@1, @2], @[@2, @3], @[@3, @4], @[@0, @5], @[@5, @6], @[@6, @7], @[@7, @8], @[@8, @9]], @"big": @[@0]},
        };
    }
    return all[@(preset)];
}

// 1.1.7 viết lại theo ảnh mẫu ZaloZen của anh: nền trang và nền ô tách
// riêng, màu mạnh (xanh) CHỈ là điểm nhấn — tab đang chọn, công tắc, dấu
// tích, thanh tiêu đề — không còn nhuộm đặc cả bảng như 1.1.5/1.1.6.
static NSDictionary *ZUSTheme(void) {
    int preset = ZUSReadInt(ZUS_KEY_THEME, 0);
    if (preset == 3) {
        UIColor *bg = ZUSColorFromHex(ZUSReadString(ZUS_KEY_COLBG), [UIColor whiteColor]);
        UIColor *bar = ZUSColorFromHex(ZUSReadString(ZUS_KEY_COLBAR), [UIColor colorWithWhite:0.95 alpha:1.0]);
        UIColor *text = ZUSColorFromHex(ZUSReadString(ZUS_KEY_COLTEXT), [UIColor blackColor]);
        UIColor *accent = ZUSColorFromHex(ZUSReadString(ZUS_KEY_COLACCENT), [UIColor systemBlueColor]);
        CGFloat r = 0, g = 0, b = 0, a = 0;
        [bar getRed:&r green:&g blue:&b alpha:&a];
        UIColor *barText = (0.299 * r + 0.587 * g + 0.114 * b) > 0.6 ? [UIColor blackColor] : [UIColor whiteColor];
        UIColor *surface = ZUSBlendColor(bar, bg, 0.88);
        return @{@"bg": bg, @"bar": bar, @"surface": surface, @"text": text, @"accent": accent, @"barText": barText, @"preset": @3};
    }
    if (preset >= 4 && preset <= 27) {
        // 1.4.9: 24 bộ con giáp (4–15) + cung hoàng đạo (16–27).
        NSDictionary *zi = ZUSZodiacInfo(preset);
        UIColor *zbg = ZUSColorFromHex(zi[@"bg"], [UIColor blackColor]);
        UIColor *zbar = ZUSColorFromHex(zi[@"bar"], zbg);
        UIColor *ztext = ZUSColorFromHex(zi[@"text"], [UIColor whiteColor]);
        UIColor *zacc = ZUSColorFromHex(zi[@"accent"], [UIColor systemBlueColor]);
        BOOL zlight = [zi[@"light"] boolValue];
        // 1.4.10 (phương án C của anh): thẻ tối đặc hơn Cinematic
        // (0.08) để chòm sao không xuyên thẻ giành sáng với chữ.
        UIColor *zsurface = zlight ? [UIColor whiteColor] : [UIColor colorWithWhite:1.0 alpha:0.30];
        return @{@"bg": zbg, @"bar": zbar, @"surface": zsurface, @"text": ztext, @"accent": zacc, @"barText": zlight ? ztext : [UIColor whiteColor], @"preset": @(preset)};
    }
    if (preset == 1) return @{@"bg": [UIColor colorWithRed:0.95 green:0.95 blue:0.97 alpha:1.0], @"bar": [UIColor whiteColor], @"surface": [UIColor whiteColor], @"text": [UIColor blackColor], @"accent": [UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0], @"barText": [UIColor blackColor], @"preset": @1};
    if (preset == 2) return @{@"bg": [UIColor colorWithRed:0.95 green:0.95 blue:0.97 alpha:1.0], @"bar": [UIColor colorWithRed:0.0 green:0.41 blue:1.0 alpha:1.0], @"surface": [UIColor whiteColor], @"text": [UIColor blackColor], @"accent": [UIColor colorWithRed:0.0 green:0.41 blue:1.0 alpha:1.0], @"barText": [UIColor whiteColor], @"preset": @2};
    return @{@"bg": [UIColor colorWithRed:0.03 green:0.04 blue:0.10 alpha:1.0], @"bar": [UIColor colorWithRed:0.05 green:0.07 blue:0.16 alpha:1.0], @"surface": [UIColor colorWithWhite:1.0 alpha:0.08], @"text": [UIColor whiteColor], @"accent": [UIColor colorWithRed:0.38 green:0.56 blue:1.0 alpha:1.0], @"barText": [UIColor whiteColor], @"preset": @0};
}

static NSString *ZUSMinToStr(int m) {
    return [NSString stringWithFormat:@"%02d:%02d", m / 60, m % 60];
}

// Hình cho nút mở bảng trong màn hình chat: con mắt tím vũ trụ (anh
// duyệt 2026-11-28 thay bản cũ cắt từ logo — bản cũ bị dính một mảnh
// chữ trắng), nhúng thẳng vào tweak (không có file rời để đọc lúc chạy).
static UIImage *ZUSButtonImage(void) {
    static UIImage *img = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        NSData *d = [[NSData alloc] initWithBase64EncodedString:@"iVBORw0KGgoAAAANSUhEUgAAAIQAAACECAIAAADeJhTwAABLdElEQVR4nO29d7xkVZUvvtbe+6Q6FW/dfG/nRCNNd9NkkGzANI4JdUBMiJGfzowTFCfovHHePB1RRx0dHRQYhREkKYKKoIIguelu6Hg733wrV520917vj3OqbnUTRMTwPr9e/eFSVffcU/vs715xr7U23HDD9ZlMBhEREY7Q753imU+n09deey1YlhV/9Ice1f9/KZ580zT/0AM5Qt10hCf+SOgIEEfoCB2hI3SEjtAROkJH6AgdoSN0hI7QETpCR+gPSP/vBqe6R05db+kPMJYXiP74wcCnvHgu1IGH/h+C6o8KDHyG1x0ixM6viAAQsHuuiSh+iZ1r5if/ME467MUfBf2RgIFPXbyIeOhkIQAgdb2j9tqP94wJCAlpHpL2tUTUAaxzz6di84cH5g8LBut+g0hEhND+Bwjx2/avAWJ+iN/G/xFBm1u6JBMBJR90zTAhAcVTTp3v69wLOp//4VD5/YNxKBMkk50sbJiXMMnsEyTSKNkI68xnci+k+ZV+uG7oKA0gwBhGgkM+xxiNhHGIDmOX3zcqv08wOnxAnR1GJJyffUBAIKD2B/NjQ2LtXcmEFRCQ4sWeXACEgNQNiYYEKqKnTivBoRMfX5NcRvNQwu8Tld8DGHjIWsT2D8AuBYCUfMSgvYARGB46Qmrric5Hun13AiLANtrzvEIISKCxzQMJq7XFFOgYFSLoyKxkQUDX++Sev3NIfqdgdMNAiBivfMTk8876IwAGiIAISNgFEmCy0IkBaACAzm+7tu/pGR6D4j855AIigEQRUYdp5m0u1B3MAIBizutC5XcLye8IjKdKJIynGwAIO0s3XuYsnuHYFII2ZokkSf5j8R+w9qCpjUYXcIRdQl93NAHoefETz20b4li6ERISEeh5aZagAO0riYCIur/wdwLJCw5GW2x0hFGiFZAYtJUxAyCkDjrAiFEiObB9RcewxVg9YNvUndcwmGgYnJ+gBMe2tm7bVZ03AEC6rbQJ2uYwYXxjnQhJ0u2/6qAS43GYifwCQ/LCghEv3GSIDFlHpFDbF+vIorYlFQt8RGQIgIy33QdsKwyGiWaOkdOAiPEUISUwU+J14PzsxPNGQIyA4llOTCoknbCIpljXtH8NCSqx/qCOlOvYXDqRWHTow75gkLxQYMzbHoiAwGKGIIyNHEBkAG0WScz/eK23k3xjMGIblpKPEBGRERECi6FMpFXielP8fUht8xV0xxkhokQKJfOl2/YtEQDpeI4pxoOAiHSbk2JjigAANRHoDkLxtOt5C+1wR/WFmsTf8iZttkVkgIwSGAAwsUoRkYCItV2JGAOMQWLJ/BICQ2CYsBBjsZpAAABNmkjpZFrj2T7MZkUE5IwjMiQkREYcGDDC+EoNijpGLBLNqxPSRESasI0LaUDSCQagQWObSzr6Xs/rmK7H/63n8bekmFs1ALBE1MfiHBkIBFQgARnTbSZABECW/GRtBR3/giGyxNZBLXVEJDVpTVKT0qQ16efywAlbAWfIEDlngqPBUSAyBoJ0sq5jjU2gAGKNoimRTkCkKBFLAJjoDyIdCy6cx6PbOzncnnge9NuAMa8hMLE4ETGxnxiJJfljAxUcrG9liACMITImAAAoAQMBEThjsdwnQlIUShkqiDQpIv1MX9z2yLHtX0NbSXSbqU/5K2QcDc4MzgyBJkOBAESktSJUCKhBx1+qKWY7nciuebcxhhDaGh0gXoaoIXHgfyv+EM/3D+eRYMBicyc2BFlbztSCOakjBgyBMUQEjsQQCBEBOSKPtYciGSlfUaieAgBnBmeCo8mYEGAwJhgwRM4YR2QMGLS9M0rWACmtNChNUqpQqlCRVBRqUkREpCUFUgcAgMgYCsFNA02OlsEsBZK0RMaAdBwUI2KEShNRhwdiyxuJNBFqRAAiRgDENGoADbFug2dcRs9Oz4MzDnHlOlPfDumxWN7HkQpEYMgZcoxfIiAyBI4AkiKpQ0mh0mHn1gyFISyD2RxNg1mCWYl4if+qY2Yh61KdlGjktsWFCIyxWKco0Jqk0mGo/SBqRsqXOpA6aoMtGHKlpSlSJneQRNuOUhp0YiQQKVIEpEnFIk7Hj5coIUjixACU8Ed7XL97MLCDfKwnMfGtY1MVEBm1GSWeRIacAQNI3hKRpDBULanDtojjBrNMkTK5LdA2uInAgFhbwyPnnDOmFEkZRWEURlLpRHkyRC44ZxwZIiaqVyqppFQAAJoBE9wwTcM0DeSISEpHftT0o0agWopCrZUmFT8YY6aBtsEdjoJAaZKxAtMUyyutiYgkEXTYQieKB5gmANCx8CJ4fir9eYABAMSQxb4DYeIixJYUESAwxlg8jww5g1iqcAJS2vdVU6oIgBhygzspI2PyFBBfUFgdytZsYz9nJmPIGGeMa0mBH0VBpEjbjpHvyQ6PDC5ZtmjJ8sWji4YHBnt7evKZXNpxbEOYTDCttJRRs+mV5yrT0zMT+yf37DkwtnPvgX3jEwenSuWKBmUyI5VKmaahUYXS96OqF9V82epISIbM4CmLu5wZWktNmpBAKyLSsVEHCjQRaM1i81cTamqHUghIJ2KK/aby6vmAgRgbo7EjxRF47NwxxgGQATAUscnEkHNmEKJUfiAbSkfI0GSOyTO2SHM0GUtsKoM7RBoYceRhELZavlQqk3GXrlh80qnrTz79+GOPO3rhomFhCgCQKpybK83NzZZKpVKpVK/Vm62W1poxZtt2JpMuFouDg4O9fX09+UKs3uq15pObtj9w3yP33fvgxoe2HDwwGYF0Ldt1U4jgR61mVGmF1Uh5yXMimty1RRqBxQAQadJEQJq0Bo0JW2gAACKNCtq+CEFshxG0tdrvAgyGCKztkCYeWCx/gAEyDpwxTkAMBGOMIRNMRDJoyarSUjDLMbKOkTVZqh3hSCIYnAshhAxls+kpqfoHi8efvPb815x75nmnDo32Ky137Nzx8EMPP/zQw1u2PLFnz96pqclqtfprhyuQ53oKw8NDy5cvX7v22OM2HLd23drRkQWRHz3+2NYf3vrjO2//+dYtO73QT6dcO2VJGbXCmhdVfFlPZBcyk7u2cJG4JplAAqBJEQJpqTXFHgnqNh4xfyBoUr+pC/IcwUgCMgyRJb4pS/xqQmSMIWPEkTFE5CgQueAGEbXCeihbBhO2yLl2j8ksIAYscaYQkTHGGPf9oN7wMpnU6Wef8Na3v+Gs804RFtu8edOPf3znnXf+dONjG6enpw4bD2OCMYEIibMS+/nt6JImIq2UlkTqsCdZuHDhySef9PLzX37GGS8eHhrdv3vi+u/cev21t27bud1iVjabJVRh5DWjkhfVpA4BgCG3RNriLhAoiGIW0aB0bANrncRRiDSoOMYQuyl6Psb/nOTVcwGDxbdn7Q0GZLwTcAVAhrF7xWLDyeAWQx4oz4vqHA1X5FyzILhFQAwNzjgBACnkyJA3Gk2v2Vq6csEFF//JBRf+SbbHve/++7573Xd/+MM7Dh480BmAIQzOjXbkG9vmi2bAADR1hQERWaJRY5ceWTveCAQURVG38XbMMS969Wte8/rXv27hgsX3/eyhb339ujt/dA+RLuSzjDFftpphuRWVpQoBgDPDEVmDOZIiIglEsR/a9k5IIzGC2M9niX+vNWo4JNz7W4HB2lv9jLX95Nia5ozHT8+BA3KGTHBDMEMqGaomILhGT9buF2iSJo4mQ8GZ4FwQKA2q3qh7LW/9Savf+YELzn356Tt3b/vWN6+6/rs3TE5Nxt9rGo7gPHZ7CWLfmxEoRaFgtiYt0AIgy8gBQqSaiAIAlPITF5IUACjtc2bHjNMOuVJseEdRqLWMH3LNmjVvu/jCV5z/ysqsd9V//s/NN9ze8lr5fAYZBtJrBnOtqKJ0BAC2SNtGhoiUlqQVAGhSChXpTpSdqAsPleiV58Qfvx4MAM2QMeAQbz0QAnCOjCGPjSJEAcQ444KLSPq+bKXMTNbud4weh+cRGVCIJASzGDIhhOd7c+WZtSevvPQv3rL2hFV33f2Tz3/+Sw88cD8AAAjbtBkyIo0ABAwBiBQC58xAxl1jdDRzxnj9nsU958y0NnlqYrRwqh9WTZayWC6iRqAqE7XHR/MnzNX3mKIgwN1f+xlBpJTUFMXsTKSJEi+BMVRKShUBgBDiDW98/dvednExN3j116//n2tujqIwW0hrHUXSr4elVlQh0pwZKSPPUSgdxRpdg1SUiClCiHU7JBHjOEisn4syfxYwEuWDiBw4JnEk5EwgtL0wYIjoGsWVPSfsr2072NhiMCNt9jpmTjDTNfpfuvrNU7WJ7VMPC+Qms/LmcL3s51fQ2z788pXrRr934/e+/O//se/AGABaRopzpnUcZkBEYMwARGSGzfNpc0RREzmu7PmTDF9U9XYuzZ/5yNzXc6mexYUTDlYf7zWPThv5g/VNve7q3ZVfmpjJWgt2V3+1qvBnY6XrD3q/UJoEM+rBuCatVKA1ESgEUFphHL5FiqJEgp199lnvf//7+/IjV371+ltuuN20WCplRTIKdbMeznhhHQAcM2diikhqUHFMRYEmrQiTsAiBQgTSGgl0R60/Kx7PEg5pO13EY7mEwDiKtjPMEZAhByKDmwAURHVX5DJWPyIHQgYcmagG1VAFhrAtYTZn5WnHr3vlPx2fPbp5663fv+QD75qYHTPATacKSCBlRErzOPDKhGG4QIyx1Kqe07PW8LbyL3LOsCCnLzVY8rYu6z2O6fqi7NrlfWtNw5lpjKE0M07RANtVA8vccyaam13RhxjMRvcbjpWF0Uh6punaVi6KWnV/EoCk8iMVGIL7QQCgheCGsGJT4K677r7rrrtf/OIXf+ADH3jVn57z5X+75tGHN2XzKVswwSybV+vBjBdWIx6mRIYR00jIgBNpzrXS8Z4UI9Y2qOKdNN2Ouj9z9OyZwUgMWYzDQciRGGNMMDNGoqOxI+VHMszZ/ZbIaNKMMc44Z5ZtZAyWdiw78qT06U0XvuIVF53083vvuuIz/zF2cFfKNE2TRzoKI8+PvHy6h4hAM2TCMQuO2eOHjb70mqNyJ9b03ERje39muaXcFT0nVYK9DixQksiuOrxPQn26uQ2irCsKzWh2efosgGhn4z4J0VSwWRiuRt2K5pDIC8uOlff8ihc1A1lCZNXmwVzBLeTz45MHZssTAGCLFCAyxoCwFTYB9CvOf+XFF7/9yUf3X/2f19cbtVTWDCNPqqAeznphlSF3RI4xpkmD1hq0Ik1axQYPJB4JYOwtYmfv9umVxzOBwQCAI4sFt2AGQxGzAudCMIOhEcurQLW0Uq4oCO4gIkdOAKTJNtOGMG3TLc82V6xa/Od//7ZqOPuZT33psU2bXMs0HR5EXstrSB0U8j3nnfvyu3/20ygkjjbnTs5dqFWUMnpda4knS64YHHYGhnNLqrXGQne1hKbWhmEIssqaqNyo7K9sLgfTUgdEMGitMYVRinb32MsRqUXlqpxsRWXOWBRJyxjwwznOzJnaRkOkfTnXDCbT2dSbXv+6TVsebzRr9/zqZxxMUxiG4QhucmaWayXO8cKL33jicafe8j933/fLB50UAmipZSDr9XBWaelaPZwZSknSSpGKgSGmIY4pgo6j7oRxoP4ZhdXTgpHsPbTZAhkKjoKhwZALbhncFNw00AlVExm3RIokEYBgFgI6hrOguHhfaR9p9JvR6976irNfu/Zb37rqlu/eyZlKZ1Na6karwQ22ZPGiJUuXvf61F0xNj//tJz7WX1wkmO2Y/UXn6CAsue5Ij3FUhhZmbXvhoA6r+UbT70mnmRFms7bn+woCnzUf3/3YZGN7S1ciHWhSAk2TWat6Xsx0cTY4ELEy8ciXDU+WHDY6ar90V+tGhn6ltRfQ0NpvhBPl6szatSvOPuPMs1587neu/++9Bw5s3rylXm2k7HTKdAl4pMKJ2r4Fw4Nvf/uFpang1htub/lVwxRaa0lBMyz5spUycwIMpSWRVqQJNGmtGSEAkYyDVwSgUT8LczwVjEP8uzgWx5HH3CCEZXLHFCmDOTZzIwo440RaaQmEBncEswW3erM9uw+M5XKZd334jXU98X/+5fOVcr031xPpIPBCYYiRkZHjN5z4pje+KfRDQv2uS99p8HzK6jNFRvCeMwYu9KNwIqpm2ciQWLx+dSqs02w5WHlUynaV4cLGxw4+tHVzC6Yrcr+nyopCTaSBGDDBzOX5Y9NG/97yfuCcc/Jh1mY9gaqSgLxY15S7NYRB6EndDFSlGcxGujVTHRsYzHz3mhvHJyYa9UbL866++qpauRXU7d6eoenq3qY3XWnO1KPp0047Zf2ak+/96cN79uw2LUOD0qT9qN4MyzZPm9xSWhEpSQo0EChCAEiEFRC1ExuenjmeqsDjvf1ktz92LOLdIWRMMENw2xbZtOgtmCsa+oAXlTUFHA0E5piFgj0qDGPX/u3rNqx52ZuO/+7N377jR7dnrb58NluqzRDB0iXLL3nXu4vFfjeVKfb0TU9PXP6Pl/sBZQo5k7lpYzhrjcz4TYMXB6yBtHZH8iJowv79wYZT3ZHFQqRSE+ONh7ZtnYp2VOTOSDeJFCLTGgWmOBp5YzgIIQjmUjxHYAkyDUhz7WT4Ao8qUpeK5tG+KqctS2ry5KzQuxphqTfnHDjw+PU3Xf+GP33T5OTk2rVrwyAaGRp58pFJCEavu+VzDTXrOi4Xfffee++mTZtffNqZwlq2a8deJgAAbZERzGiGZdQgwFJADEkzQuIACoEDkY6zKJJ0oqfX4fiUt+1QIAEwzoAhcMENhsLglsld1+zJWAPr+l7y6g2v/fGmOzdO/zSQZU0KUeSc/lMXXzTX3F1c28iMtL74pc9PTM30pvv8sNUISycdd8bypatOO+W0s88688GHHxoeXrh86bK/+dhfXHvTjf09wxkxkLUXFZ0VebHMtYYFc9OYLaLrGLzhR4U+PjpkHhxrMbd1sDyzcfyBcrSrLg9KHXIwMmLQ5kMOFj09leZ9Bg1YmOdgZIy+3pxr2j5wmKsHfkgl2I5gCuGEUIsk86JSPdjfCmo+1Tx1sNE6+JUvf/bYNWsR6bFHNy1bsqS3p/Cj2x55cvvjN//ghnJtEsxIKq/lewTRiuUrM/bAxL6ZSIcaJBAQqVZYJmIGs4hke/dDEWoA0pBErghJk35as+qpnBFv2sWWLUNiHBkSMsYYcM64YFww0zHzg/mCaxUMbkfKIE2C8VbQ3Db7i5NetmTLwY3f/rvvmJz3uIVSY2awv//k1Sde8MYLlVTHrT8BUBQKPblc9u5f3Pndm783nF+5Lv+SmWjatQZ7U4tcPmBSJm8WLCmU1Ltrlf6MO1xIH9jm7ZudHJeP+yqoq/FAVTOil2PKhkLWGG0pX6powDwmyxY0PdXvDFnMFVylBWQdp6/g8CU4W/J3TznlsGaIVASNFjVYaJk869qTk/4mw+4Hya+68ntf+PI631P5Qs5O2Y7rukX5kleeimaw+cmN99x3F2NkW3akxI6d2zOZiWJ2WFc5ACmIANAx8n7UUBRyNBhA7AMmlm0cK4lFTncyXhckT+9ntPmFElbBJN2PQEUU+Kqyafquz9w6UVZjrXBOah9AN1qtnqI5epL/3R9/5aFHH8ml0p5fLzUrp5x4xt9/7FNPbNmcTqXCKLQcy/f95SuW5YvupR/4nMFTjlFYmNkQNja7Vt9gbtiGXlPnHWXVWmGdqhHzDSxIHyvhzAH92C7vl4xES5YL1vCAdVTG7GPgTDT325Qacpf2mcsIMJM3bHBmGzUJnt+0qcXtSC16kbVwZaFvR+bAbq+uA4Kix6OmW49akTQyMwd3I1qLBgdndwf3PfCrN731T2zXUIEOIn9kdMjz/UWLR1/6srNe/erzL//Hv6l7FdtwuEg16o1mfbtppl2zh6OhKAIAx3QjFSitGKCmZNsNOqEYRCRigPrpJJU4FAIESHJjkkKJ+CZJdhdprUkrqf1quF9SK5QNTVpDpCI1MNjbu9S49vpvTpdmcym32po+euUx69dt2LD+pHXrjpuenhSGKPb2GibmBjPDCwauvPKbjzz+6PL+EwxM3Ttz00h6fdboT4lU2ki5ZNfmoBoGRhqzMpM2rVq9+ejUPfuj+5tyhqPZYy1aYJ2ShoG8nZnzShnWvyi1fDQ9bFqsr2DokJl5XJku7N+dUoqiABjnjZIePArXneUMDLGdm3HvtF9pNQNerXuyXpGOyJucg5KVcM9nPvPl17zhvGVHD9crzWbNd9JmOmOPT9gDA/0rV614fPOj9Ubt+pu+awhhGalIhX5Yj2TgWgWOBiBoIkSDgSYghqgJCQF1nFCJ0E7/QewEy+ZRYfD01K1LqP2PlI5C5UfSi1SrJUuhboW65UdB30Ax06+/f8eNtUrVtaxqa/aE9Sfd8J1bTzvpxQODg62Wt3TpCsPgx5+8dvnq0aHR/kaj/un/9dmMOWBiJm0W+1JLC+mFvble1BaXHBUwpotFJiOwmeVwc9/sgQl/cz2cEmj0WkuHUxsoSuXsIiiWw9FhvrbfGTZNlIFEyUwLUi4WB/jiJSmBPOMYiGxmUj1we3Pj/TXNFVk6q80COVO1qYbcb/EUSZHHnrDZqgb7Nz75wFe/+nUAsFPmwIKeYzasSGWs/oHenmIBGY4uWPDxv/67z376c5pUEAWcG4xxpUMTLAMtaG8uMeSIXJNUFLXTxhDjzeFYK3eShbum+jAx1eamduZerD5idyVOu1MqCsHT8a4XABBjAg7Unjjw5B7LcBqymiL7za+78PTTzurt6xemkU6llYyWrVywYs1IpielIoWAN910845dT4wW1miykTmMGzrSK9f285Yb7BOCMdCUNhyPQz6b4owfrO/3qUygbJEzMOX7UR8bHcn297vu2AEdMW0Zerpay1lZP+C20LYBqDBTVKtSFllUr6jmnJgthaWNgV7s+H6UShnk64zR79E+rWfTZs9EOOHJpsv700b5m9/4zoc+9H7TMJVS6UxqdGn/wEhvo+JThMViTyijl5zz0ndffOkjjz38q0fuNbiFCESqHlYJyGIuABKi1lG/uRxITIZbY1nFkOmOWQWQZDbR0+iMNmLtjOPOe2gXDWmKt4W0Ikkq1EQGNxRF5cqBIPJTjltulU9ce9Ipp5x8zIvW5vI5z2uNjIwKExatGiBUggslVXzfa67577y5bCh9dCDNlNGLaEaRKM1Cnhm9vSlEbHm6x7UrTWDI01lmmpEGn6MhVeDa2VFj/YAxumFFsVWiLX7VSnszQc1xrNVLs7k+NrjUsFywesH3QCtZqUaZogh70NwHkcJKzZ+ajEYWklZNUYryUBzUvTtxnJChEgjWQIa2br/3zjvveuUrz1eRUlJlsllEzBfV3FSlf6A/k8n6Xmv9uvXLli9ftHjRLbfepJQsB+M6FjsGWNwlIE+HG/pekTULV+/6uMls0priFNN4luOcq0OzvLrBoE5qAQBgPPOkAJO8G0BNxIk0kAZUSIYvW/VwikiZhtnyvGWLln34Qx/hgguT27ajIDrupGOCqMkFKolaa2RoCWts19jPfn7PMT2vWuCcfKA1ZYkhhsb6xcutIKeAp/tYoc9otWhmNjIMmpnzuWbZdIrNotaKk9nnrOSBc8Lx7uAgf3Cbl3WDvfpRHfh/suI1tZq2cnjvQ3vHpvaFVFuycnCBu2xuB1Xq/uhQZqDf0ozPznGlFUNZcN1Ws7UiPfrW1y+96QeDt+9PEYEMm4D9RM7VV337la88HwCRIxAopYQQqax52hkncHCajdrogoUHD+677L0f1kre9qMftLyWIUypIl/WCLTJHEs4P5/8NgdmcjvJs+ua6HaOdUdMUTcY1JFl3fW9QKiRELSAeCspzlFC5DxQjXowiwy1UgBw6imnn3v2uU7KSaUcwzRGFw0PLMhblqF1QWviggOAjCQI+MFtt/leWM6UlX+wz1iTEqOCRZHMigob6DMKg8I0WBgq34syLhubq1kCwRahCpUO+jLLbRrImdZwvzt2cG6mFe2nX/1s8qo1xTM2Tz65bXbrxKP79tWeLMk9vamRoSfXL05Xs45FLJzw3JV6cMni4ppTs9UZuXe7R8TCLPMUbdnRmPAC4GAbuUAvjKKwmFp57z2/qlQq+Xxeaw0AcSjQtlPp0TQgaoislOV5TcuyTj3l9KGhof/53nVT05OCG0rLIGporkzmeFQlUHH2W7LhHxtTzxAoFN0yKoGks6NMGmMMQBEyQk5EWhPjGGm/7s/GQxSmcfaZ57zhdW/iHEnrBQsWGC4uX7U4iqSSOoYhJsYYANz547sMKDispyiOWpk/Pmv1zFHd942RQbN3yDBsFrVItqjpydGhnDVibDmwTcoqAiEwhxWNKLe4dyCbYXc+tP+hysZHG9dONrc6wtxWuXd/fWOkA4u7udSwaXHFqzxVY2Y+jPyD5QYpe27SKuzwTz4319OwqtvUosHcwdnqTffum4I5SU0C0CQFE3l36d7JsUceeficc85VSnPO4rnhgsXCZmThYCZTj8KAFPb19S9funx4cOQLX7liZnaWM6G0jJRHRCZzBDOIVKgDQMQudUHtCODT6ow4lX9eszNkmnRSzBin0IEm5IAYqqYv6wyZ0tJXrb+97O8GBoYWLlzAGIt0MLK0L5Nz/SDgjDHOOpnzRCQM0Wg0Hntsc84eyJgLh9j6t719RTYtb7xWpLOQTTFgJCzID4klJWdiym+0QiRW8SphEIw4J+6s39nwqrabWpB3D0zU7tl756baD6dbT4TU2tN4oBVWA+WZzDa4xZnlmkNpvtRrpSztLOxZNrgotW+qQQS7dgaIjRPOSUuyHn+wBWQJV6WjfqVkxGuMB14gASHSjXvvuf+cc85NNnXiumiKc1MhDCM3mzr2+NWbHtt61MrVcWbw33z08iuvuvKxxx8UwlIqkhRoJUfTqwQ395W3CDQVtjUAxKkxScXhU8EA6MrRRAKN1K5tiUkTMGQgKfCihmDcixqrlq4+77yXnnTCyeVKqdhbtB1jZEmfMHgUSYOLOLk+VkOdJbBr187x8cmB7NFSq8CobNtRT6UNt0gDvRBVgUIRKpVdaI22eP5BaDWiuu8X04PbG5tm5LZIeU1ZwtRU2lz60/u3Pjx3YynaFsgmITXCklQ+AtOgAcExMpaRc+28a2a1sqfmgn6nMJDDWigzGbZ1W8POiBPPdwNJD94nFaUcw5UKFdVMzz554UXbZ+/YCfTwQxvjkXdXi8RPITiPsxGOWbeqPFuLWqpcLR911OoL3vCmRQtHb/7+jUKYSkkCNV7bZaBtoKWTRH0gQAKGoGnelErE0mFOXzvZGhmL/QtABiwGiSFTFPmyicgjJR3HeutbL9ywYQPnxrLiMsPGJatGEg4QsfrpFGIk+/QAsG3btki1UqlhzbACYz+9v9cy8qMLYPWAe7CkNajsgOmVdWsGi71ms8nLdT/Urao8UA7GNIYNtX9n48GGd9Ke1hMz/tZIN+IdAqW8mH8JyY+qO+d+frC2pcdZOpw+7tjCK0eLo4qRV+elepjJsGWLUtWJqFZTJ16QCjx4bGOzKbQpXDMsZI1muX6gHo7bbGBsbI+MIi6MTuU/dCxLBhx4PJXFgXyrHjiOPTQ4PD6+/2N/ffm2bVu37djBudCkFIUcGGMiScdNsnhkRx90546wbiQOeZGUeenOZ0pHXlhnyLSO0mnnIx/862VLly0YWYgIq9esWLJyNE6Z6bACsk5BRkdOwtjYbgAwhMuFhYy08LQZNhqRYSI3dRDodAFVXYWzzDLMFvlMmClHMDJMzEodhVDdXv7ljw7+qMFmgJECqZMEZKVBayClQ1/VPFmp+QenGpu2l35wz8RXt84+lMqyoWEjkxK1ZuQ6OLrQDJoRMTzqJOu445zBHmYLcK1cwVraCuYQjZw9MjU1NTtX6lQMdhN2kVY65ZrrT1hLQEuXLEmnM++55L3nnnWuVKEhLEQWUaBIMkiq3whUxiimjNxTIyKijQB14QEISY1ukqeDHAB82UTO/ahZyBb/1yf/edWKo+v1WqEn1zeSLw5kY6ujnWYIXRgcQvv3H0BwVFhizpBp2AojzhgqEYZ6YMisTuqZ3dQ/ZFiWJm1W/bmKrgthDOaW1ebGiFTZP5A1otsPXMl4p/tE55Hi3H0GyOI6QE2R1srX09srj1hPDqxftHx0wNgyVpfa6RthJmPenDZyMLrSyPZjeoy2bDcz4KzOvvoH49VZ8WCt7pXm5gYHBxJV8XSQAABjjIgyWVePFLMZd+/efUcfffTK5SvTbvqmH9xgG67UUmuFjCHjmiQAalKaVFJw2hUXScCgdlVvomyx7a8no6BQBZzzUAYLRhZ++EMfWbduHSI/dt2L7IyRzqS01t3DfZah12t1BoYEzbnFmWFwkjoIJFch7+0zOJH2Gdpg9/HoMVFvtubUDulpA4uu3VOVbiOcVhTavIqREe+10CFmYrvICIAhF+iYLAXaDnV5tjm758BgPmMuWZCvVTUZQFzObtdhhJEPEPFiyu5x0yFr1sKGITgDO4qwXq8/7ZJ66nNprXP5rG3b1Xq1r793x46dl17yXkC45fu3WqYV5x4yxhkIBbIpawSaHRJzmgeDnhqkQuzUQ1IgPWColbQs84rPfH7DcRsUKTeVtlOmm7a6kXgmhuiQH3gmZFdnz6tRwMEtDOS8GlkcKzPSBl6aVtmC0CGMHIfKY/jQ4P37t49524btU9JWrxU4gbYj2Qp0S8lAkR+XX3YzR2w9IoAGbYpUX2bZusGXG5Cp1OoelfvtAa2xWLS0Qm5hfVp5DWKWmJtTc9NRf97a5c1NB5OCcQYFAFNGEcAhEYtnx8OyzcXLFpVnq0cdtbpSrnzh376oIrr1jh/0pPuiKNAkmeaadNu57twWu50+TBBpv0m0BXIA0qQYQ6VVJuP+++e/fOZZZ4VhYHATGZNSdeb/18IQk5QRByOF+RbV0nberwAnEAxVRIjg+fqJR5qNkrXgKKN3Ma2Z6nGNM6KdjSdnvjvtb22Fc1IFmrSiKKJAU3BoB5AYjqQ0VumoFkzNNceaUfmU0TNkAWarDRCyf9AxTGZa2JjG6XGlIsr1ilwP7turcnmWy5qT9cA2MqbIaK3Vr4OhG49Y4Fi2mcmnodLsG+wDzT79z/9C0rz7zl+mcz2+Xw8x4CDimsGuiG3yPzavKuY1N7TrQ0mTjG0qYbCv/PtX3/jGN7X8JiHEhp3SsSuCzwkJAgDIZnoaMPVw+XpkIHWoIs/hlLJBa6yWZf+oOTsb7niitf3+aHaMDBOKZm6EHTtsr+kxFkTSVyrUJLXWsWTtqnbFbp1HEKcAqMnG9o3jd24Z38rBXjLcO1tSQYhuThtpNG1eKtHW7dH2J1s7dwZow2wlMsBOO3bdVwwdg5uG8ZuV2cXzYNkmF4wzTqB7e/u+/NXPvf0NHxiwjrHMHGfGfEXv/LzMgwGJ/u6asrjwIq5fR4ahCvp7h15+/vlzcyXOBUMW75dorZ+lDPIpWBAA5PNZAHCNQiTroZxT1NI6jFRYqQfVSiSILVpm1cvR1HhYKkvKqIVrxIlHLww8v+qVbSMTyyUCDaTj4DJiXFbbWVXIkHMURFowwZlRCfaPzW3MZqGQN3M99sT+0KtrtBWaynUVCgjqkF9qDJ6RCrQaOa3QtyDry2lPTgmT53NZeM5M3wUJCCGEwSzbDKVf6M989M//v4XZYxgTnAmcxwG7VxNAJ0n7qTekOBELNZElrJm56Su/+Y3B4T4AprUGBGAEREr+ZsU5Q8ODAExrrhRJ1QjCutJxFaN0HEznaNFS+5w35wzUfk2lhhlm9dqTe997ziXH5l85yE4fsNbnrYWuyJs8xdG2ec7hOcGstu/EAQAZc8wsQya46RoFpcNSsGvjnj2ObRsIyKFZZjO7pdfQvf1GxlKGrcMJ2vPzILRgYJ0bcKr5B0Plua6Rz+V/o6eLSWtijHEulFK9/cXxvdPv+/MPPj75E6U80rLtyiUc0R31iNkwTss9ZNuJGKEGBoKApJa5TPaKL3x+rlT6+N9+vNloSSU5CE0QBJFpG89tkAgAS5cuAVBaS85SkRKeH2RWWEEZD5Zq5UYl1L09TqZniC17UaoxFU1uUvlhJhZEwytS7xPv23egvLe1d19lR8Ubn/HHgLd8Vdtf3zTr7cHY/iYgIAOtvD1ishoQZZ2hpl9typm9penJKZlx+awnpdTkc22h7fJFi+xaSasGRZMksuxH/7an5jUMG7zq1NLFuZ5i8Zns2mchkhoRpZT9/cUHH3jknRd/cP/YuJMyQ+Vr0J1+ZXi4AqcuBd71MZAG5IBIQBwYZ0a5XM4XCrffcfuWLZu//O9fzqTztXrdMEQYhFrbcQTw2YkxBICVq1alDDuM6q2wlLKzKKzSwWra6o20Nddo2vu93qMzU3ukZWpkOLk9nN3HFwSCGxhpf2gg+6L+9RZbv2VLOF6etTPNn+z97x2V+xkwi6cjFQAQAzKZuyC3AZTeX9vksIIwXdIoIwh8uXylFfogDMj3CpGDWkUWh42wIZWmlEuBZpxCkjLjGi15cOWql1i2LaUU4jfTHGEklVLF/vz3vnvLe97z/kallU5nAtkg0BqU1koTESOi7qq/Q0LonUpninf34t0MgGQT0TbcsbGdLzr6mEiGr3z1K/7r699ac8yaqelpIhH4kZOyfu0Q4/W1auXK4dF+b6px3PCSUlCJDN7wagLTbj7fmhOzDbl7urVikYMBbd9Z91phXrn1X5hewEIdKdHIlY2CadsmGyravzjwk+2lX2WM3pQoVMMpRREQMDRy9tCa4tkCMs2wxYCnzAEgQ+uWUmEqkxpdbDACJYkClS4y7UHLl0JgOo3799dC0VTUcoy0Blqz5mh4DnbtYRT4oVaUy2X/+Z/+9yc+8fcGt2zHUZEU3JI6UEppkvHkQmIrAR2qwBMsunY/unsCABFwEK6V2/LEpj179px++osveMsbv3fj9SMj/UpRs+E/l1EiolLatp1j161uBnOWUBnDTQtHEEQUCCfSIEOAzTur99xbq5SifJYHFE01qzzlOVnPV5XAr+49MLNl34FN0xu/v+u7m+Z+5RiFrDHEwEQNBnMsnslZI8vTL1lkn7aisL7XOiolegfMtasyL47jo76nUaBlMVnGoEwQoeC84ctA0pJVRiuqenJqtr57urzLRHbSSSfAb6i9o0giMSH42y6+6OOf+Jt0Oo0IpMgxcgwshqZgIikhn9+0mI8Vdpw+BEhaNz3dSkjSsTJ2zxNPbJFRdMl7LvnEP3zisY0bP/XJT5XmavVaM5N1f+1Y45qRc8895+Ybf7Zx5ufLsicbYPZnUxxYc18VAJRWNksxDl6DbGYsXZCfmYqaTUAhB/vtwXymVpW/3L15rPRIi6Yj3Sj5+wPVAtKO6NGkkdRw6oQXL/izAXfAp2qvtZK0Rq+3PzPAVd1xhJbQqMqGp/OmgQhTm5o9RZsh27ajMVdFFP5kdS8n0CEfHCmccMIJAMA5/3WP1UEiMgzj4OTEBW9+0wMPPLBq1erdY2MGugZ3cvbQkuK6xw/+JFQthjypmKJ2wUY7BnhIoLDbBaHO/4iIUJPmjJGGlJnbvmP7F7/wxb//+7+78647X/Gq8wE1Evc879cON1Yt57/ipXk3VW/OMlTnrFnn2pBP8+E+Z7RgL+5zlyy00jYGETUCMgyzJ+/MtFp7ShOPT+z8xc5t9+59ZF/rkenwiT31hyea26QOBJoWLzi8mBL5rLXk2OJrzz7+qJRDga9SWDQgbWM+YzlLehaQx6vTxAXt3R/UajJTYAcO+ru2NnsLBvFo39xcGDWa4XSau9rDM849uVDskZF8zs6sNAzj4QcfOfHkE3aN7TzzrDN2794VyYihYCiIolB5BEprCYjEDvOL2vPz1Pu2tbyGduZJzBlEWlLIgOec/v0HDn7wAx/86Ef/Mp1x1x+35okntjiWI6V8dgnLGNNaL1my7NQzjpuq7pnx9j2xb4cfhIYh0rY9kMsu6S+eemrfssUpr0m1GTqwTe3eGx6sqGaYqjXZrvKmOXhkX21XM/IYA0dkBGSWpk9cnj0pIxa6uOjMofe86dRXB4GqNeTEbCiQy0i6PFXIOoWM02iqVkNZFkNkvsJC0eSGGttfnp4NUUSVcGK6OdYKKg/M/s+Tze+/5Y0XQCe8/ayktdZaCyGuu+66k04+cXBw4Nxzz7v7Z3dLSY6RVToMZdPT5U3jtwNiIbWgU0gI0B0RAehS4HGrDE2d9mkQyy1MmANQIwk0GTCtqMcdqlan3/LWN3/rym+uW7f29DNO++pXvvqOd18cD+5ZjCutiTG4+F1/9v0fXjrZ3PPTrXev7D+xxx3uGTRMbbWqcGBLlO3lK47hfQtNinDXA2HvnHmwVJtp7WqZ4zYPsse/jCA8cN+1fe7Aqp71qI2tU5tPHnzjkt6FxyxYbTGxe8w7UGrk85iiApOcQs05LF6crpZ0toCNCqWY2TcsJsaUavCejDVVqtX8aisqoR3aICsHJ9cee9RZZ5+ltRa/TkYppWI59rGPfezTn/70a//0tX29fV//+n8azDGFrZU0mBlRUGpMEqm+TL8tMlP1J2MYujb56DAwgNqSK4kOIhBoBA5ICJqAkDiBJkQE7gX1lJXTWv7ZhX/2H1/56i233PSnf/q6e++954tf+qKTejZzUAhORK9+9avWrTlqz/a9VrEwW68enMZe21y+yo56eb0hkah3iC84RRSPY0s3mTtvDfXPG5Ot4cjP7itN9+aWCGotHHn9uqVH+Q2+Z/rAa465aMPy1Rq1nValKTlT8jTWegpmrZniQDVZb6nUyHKzL6CZ8XCmDD2XWOZ+TSXVN2gd2B14stGQU02vKogpo1EO9n/6fZ9xUqlYBzwLEvFjzs7OXnzxxbfddttf/MVf1Ov1r33ta7aR1qRJS4YsZwzO+PskRkA0Xt0Up3y2w+KHS5FDG2ATQLv/AnTakkDcxgwgaX1GkgLBTYE2Q3TMzHvfd+l9993/+KaNP/npnWuOWbv1yW1CCCnVM4kspbRpWh/+y/eWg/FQayl7Gk1LSHPNq62FR7NCQeQKDAgPPqD2/TjEFPSu5xvOKb7m3OWnLVrzJ6vOO52Krx0avfDlLzcoNzXrrRs5cf1RR/GCn1+khImTByM3RYMF7rX8PeO1iJTPvQgZpsDOkWNyCqJ997dKE0FuAA2uS41GPZyt+zNnLTnxrRvesGtsfPnS0be85YJY8jwTDFrrOHnn/vvvX7t27R133PG1r32tVCp97WtfE8LiaBrM0aA0qOlgT1LKh6RBdTq1tjvVHbpSu17HEUJMNjMS5kgwRAANxIGINEfOkPmqxoDnzAHHSH/yU/+4bdv2Bx984H3ve9/qo9dc/a1vXfi2t0AXF3cT50xrfcEFb/ziFd/YueVAvm+iGh586ADvucbwGqrekH39zElprGO9Rn45sFw2vN4YOtY49qUIIbamXaXJa+rBqlssZEzBM30ykrxVoYntEoUaGYFKiZUqqsfO13xpmaLQm3Z7AXwkVEEtZD/n9UFWc2SrrsrNqoeznp6e8MexWq9F+/7lY5dnc7lnYYsO33/xi1+87LLLVq9efeWVV37p3790y6235FL9UqpQNxkYDIy4wBLjBjxtmf90Kc+HZFB1KOYgluQ+x0UyIIDiRlEMARkyxrgmLbhp8nQkWwDEBJabkxuOO/HGG2/4xZ33X/TOd1988RuvuOKz2XxWKcUYP8wkiUG66667zzvnosXF04fTJ2fE0SOZZZawLI4L+o3BAe46XPuYSbNcjyBTpoeEwbjySIXQnNNxL9pWU4Wenp2i6Unpt1Q2y3v7qFxpBJ4KfAOUqIZop/gp5zlrzkuVdkT7Hgn3PRH5LVnsY70LjCe31zZNPDkbbZuJds0G+/fNbN5w2vCdd/+YCITgT7WjiEhrzTmfmJj40Ic+dMMNN1x00UUf+MAH3/e+Sx999LG0U4giaTADAUPlx0FlAkhKXUkDJhVmAEmPAJ1sxjwjGAAQt/3FpHEUMAasjQdyiJs7cY5W3E0ONEoKck7feG13Pp/50R0/QsKXnvcK181ddc03zj7vdAAgTV0Nu+bxuOSd7//6lbetGnh5jh87kF5uG9ms1TuaTR+13BxdYbppETW0IK1a3PNodkYqqUaXWV5NefXQb0LQ5CqCSiU0Da5Rmza6DkyX6px42ORaM+aIo9emFp8qrBSr7tD7HolUlVphmOlHJWHz3tKT5Yenos1z0c6SPzYXjP3sZ7dvOH6DVE+j8zpcfuONN7773e8ulUr/9V//tWjRogvefMHsTCnj5P2wxdEE0AwMIgJQuu1ja1Jxxx0NKnapKS67PGRn7HDTNvH+4u3suIlo0iqiHURUoOIMUU0RaQBgEYUpo6g1708v0C3rpJNe/Mijj43t27Z+/fqXvOTNn/rolxqNJjKKTcD5L2ZMa/2ZKz699pjByfLjHk3NtcarUWWqNb67Mrl3vPnTu0qbN1eVUGQqMmWlGsxMRzPTwdbHqrIuZYNqM8ogymegr8h6emBogRBOBCJcMOgMFZyjhtz+tLVgwBo9WnAO5bHIq0JYIzfLU3nhhzQ9HUVSerpWl3Mh1sYrY//7Xz614YQNkYwOQyIeOed8amrqHe94x+te97pisbjp8U2WZZ177rmlmVo21cu0ZaClQXI0iDQm2ZlxQoiObVI932+yEwQ8ZIE+1ZDG9i44T/x1FqezcwBod7fjnCFjAgkVaVtkOXJJgWsUDS4q/njZm37Hn73ny//5ueuuvvWfP3Ttn511yV994WX2qmR9McY6+5SMsS2bN5968qtSuLbXXWuLEVcUhRA5MVx0ik4KU4IGe6xiWqTTBhKL6qijqJgxckXLD5X0YHYmINTDy03DYc1qqJqomxhVYehFRn6tEbXIyonxTWFYJVQQVinwYHzGA6Znm/60t2dz9eeT0aPbJ++76KJXf+Oqr0VRJIToCCgiihU1AHz729++7LLL5ubmPvKRj1z+8cv/4ZP/8MUvfNE0UlmztxFWGXGDWZJ8DZqDoUlqIg2KASkiAFKoE7Udt0tsJ/Z1p3o+DRgdFkna6MQSCxggQ00ArN1GhyMCZ4ZgFhEJZgtuhLKetYcY52OzW45/0fFXXfu1XCH7tb/++Y676qMva77/E3+6cMkIACipGGeIqKTigt90402vf927+zKr09ZozjjeNUcKfOHi3hHIy/E9zULW6UvzgbQzUDR7C5YQwAWzDEjn2PSeqFmVhSFWLqu9Y15/wSpmjeqsakbqlHdlc0sYAEw8Qtt/7mVdbqRoelxvH2v4nifRmwurO5q/mg7u3Tu9ce3Ji2//8c2O48Rdlw6DYdOmTR/96EfvuOOOhQsXXnPNNYODg29+8wWPPPJojzvqRy1NkYUpBZqDiLs9kdaSpNKhJgmkVGKOxt1ECABUbJgCHJZ0+7QuZju7ALBLk2PcDBIIObbbJjDOkSMzGCR9XVyrYDBXUSjJ85uRyZ1PfvZv3/n+N1z3Xz++/EP/2ghLf/kP77r0sndkMuk2l3ClpBDi6quuefvF7+9JLx1wz3P5Godn83xAosdNzDi9FloFyxnusWzBsmlwLaZCFvraBiZMqDXk3Ay0ZFhI8d607Xly+ASx4kxHNpkMaNcDfrOs+xayqZngwU1zB2cPWqhlEM3J/dPw4BPjd6zdsOLm267t6+vXWnHOu2GYnp7+13/9189+9rMA8LGPfezyyy+/7rrrLr300jCMcqle1JYGpSkCDYI5gnHBLUtkpPJD1YyUHypP60iBTnrrxT1EMKkhO4wtngmMef5gwDHOC01S00Wytxm38AXOGWcoGOMAINCyRIoxFkovaw/ZVrrcGi9Xaue/7LzPf/2TtmP99WWf/Pq3v7Ggf+jj//CXb7v4QiflAEAcRDEM4+qrrnnH2y8tOif2p8/JGwsVzEYYObwvl16c4X1pkevNGXmbcSVbnlKBsLXIprEV6ZYXGgY3EEcXW6vXuYEH1gABaEZYHtc7n2y6PaBt9eCDlZnagYnGk2no6TfzTwT3bjpwx4tOyt50y/X9/X1SyliNxTDUarWvfvWrn/zkJxuNxste9rIvfelLmUzmkkvefcstt7pmT84erPoTHK2s0VcLZxBRMNPi6ZRZcNhgSPVWNNWKSoFsBtpXWiEoQgRSsa/wtGwBz1xGluS0JXKOOtuEMrlNp6El6Hb8i2nQUoeBbAnuEuhy84DFncVDS26/47YTjj7vv6++7j//+3MPPfDzgeHe977/PatWvOibX78mCpUQwjCMIAguetuFN9/yP8re+eT0NUVX2yIs+U9KXZLe7Jy3q6km61610mhO1rwD1da012iCP1EP6oFyHME4CBNGlgmzV2JaTo+FtQlVnZblcoiOPFAq3faLzXtnn8xZfjnYOR09el/l6o0HbvyTC06648e39vf3hWEYCyghRK1Wu+KKK1asWPFXf/VXS5YsufPOO2+//fa77rpr2fKlt9xy62B2JWPMj+o2SzNMoqsMhGCmbWSL9qq3HvcXJ4+83uI9gqcQedyDjJCQVBJ6pfa+61PoWXbo4mQqnYi3dlW/BhUrH00aQBHpuO0raUlEkVaKQGvVDCuKFGdWpTEz2DvKQFz2kY9sWH9KKIMHH733ezfc5KTsd1xy0Ulrzv385/59dnbWsiwAeOWrXnnX3betO67n5u0f2Tx3PcBUzd9aDbfVvB2ONOrN2t7S/krQCKUfQTAXNeu6FSi/4fuRDtJ52r/Df+j2xvgOz/PCctnbtae8a7y0Z3r68T27xkoP7Wr+8Cf7v9miXU9O/2B34+6//dQ7vvWdr9i2o7U2TZNzvm/f/k9+8lNLly77yEc+4rruddde9/jjj/f09Jx62imXXHIJBulcql8pZfNcoFoKSGldDsYZYhzZQ0SORs7OOUYKiCMlZWAM2k3tD/G6nwaMZw9Lsrb9xTpZm0k2M/C4RyEiB0SRtD4SnJkAyJkBQCkjo0gSUcYaANQVf3+pPhtB64I3veEzn/k/owtGrr/hho//zeXbd251HPe9l77nne965zHHHAMAWuuPfezjV/zbl2VkDeWWpcx+iw2tyfxpSR1USH3Wgt5CMWwCYyhQ51OmY3DLZK5jCJNZKdFqSj8IWjKYmKvONqp1VSrLPeXmVinL5cbErDd5/IYX/etnP3nGmS+On0lr/Ytf/OK/vnHlVVdfBUBr1hz7ib+7/I1veOPMzMxf/81fXflf3wSAYnokIwY9WWuEczbPRsojAIZIpAEQkXMubJZ2zV5XLAhUpRrs86JSpL1QeZqkJt3JwKFDHb3nDga07eG2ZQXQ8QQRWNJfGDFu18mRI/CM3RPKiAAEEwDK4llEbEWVlCgE1IhkY7Y1YQj+wQ994BOf+EShkL/ttts+85nP3nXXTwHg1FNPe/vFF7/6Na8eHBzct3//31/+j9f+902RMvozSxyraPOcw4t5c6gvO6oD2+BGMZMpZgzHYihFxEPu6EYVvEgvOq5v073bDpYOlKL9nppuRAcrlclSMLlwtP/PP3rZhy57X4zBli1bbrrx5m9+65tjY7sA4FWvetVHP/rRM844o9Xy/umfPnnFFVd4np+yssXU4rpfQiCbZXzdUCpiTBBJrSnu8syAIzLBLMEsW6Qj5fuyIbUXqJaiiLQESA6peRYkngsYHTwYTyoukRgQIANGiEwzQGj3nmIIbCC7sOaVNQFHjoxzEEqHtplRKgyVn7eHqtFky682ohknlXrvpe/9u7/7RD6f37lz5xe++IVvffNbtVoNAM866+x3vP3ic845e/fevd+88uqf/uj+2cmGybKOlV2QXw3KMbmRd/qK6X7HoLRrakWVVrMZ+q3IC5VnZURpZmKuNVFujje8EhrhseuPevslb73wojebpnnPPffedtsPb7755iee2AwAq1Yd9fa3X/zOd76zv7+/NFf69P/+9Ne//vVKuWJytz+zhDTVgqm06G2piokpAilJkiZkIDjzQq89QciQM8YZCiKldCh1GKkQQFJiNlE7x/lZGu4/J0psqDYeQIm84nF1FAImzeKRA4EhTETO0GDAIW52w81QtVJGjx/VCShrDlTlwYZX8VXFddNvfsubP3zZZcesWQMAt976/WuuvvoHP/hhs1UHgGOOXnfGmacXCoWDB8Y3b9o2eXBO+txi2RQvFN1+13AFMwB0I/RakRcqX0IglS+lrzAAEfQMZI960ZKTTjlhydLF+/ft/+Ftt//0p3e1/BoArFp19Ote99q3vOXNa9asAYCHH374P/7jP6699juNRtNk6eHCShXRdGusYA+Fuqm0NNCSOmDAOocJANNSKSBSJJMUV8YQkEgp0ooktFvtq3lWeLY0s+cORlteYdd5YBg384wPVIr7izBkgiXLRHAUBIjACZTgJgMeKt8ROalaCnTaLADT45XtoW4AwFlnnfWe91zy+te/wTRNALjnnntuufnWH93x442bNgJok6dsxyZN9VZTgOkYGdfMpcw0B6FIS4pCCjRpIJDKj7TvuGY2l05nnFazdfDgRNOvAMDQ4IJTTj35/Je/7KUve8nChQsBoFQqfec7377mmmvuv/9XANDjLCqkBvyo2YwqKd63duD0HaXH5ry9nKPrpKu1MgAQaB23XSdFpEPd4MxKzipIduh0HJuK44R6fj/vt+3eediVCAA8abqQhE7i5qrx2TwMOSIicETG4w64KDAO9zIOxBCAIZfat3gagSuKQt3Mp/qnG7ubQRkAcvnsueee95YL3nL+K853XRcAoih67LGNv7r/V488/OjOnTunp2dmZ2YbjUYg/Wd4PG6g6abdbDbT19+3aPGi9cetO+HE449bv76vry++YnJy8tZbb73he9f/4hf3tJotAFjUc7zULS+sp3hek4rIU0RHF0/ZV32iFs4gcoA440m1w3tak0SNA87y8dZWhTJerjrGoN3iq4snnlFVPA8woOsQGdY+zQ0g7hITx6zivXYEzniMEI8bogNn8ZE9yNqVU0yggch9VXd4VoPyVCVj9bSiqgypIacAIJ1JH3/88WedeebZZ59z/PHHp1KpzjiCIJiZnpmZna2UK81WK/B9pZQwDNu2Uk4qk80UCoVisSeXy3WPfnx8/IEHfnX33Xffe+8vN23aHAQ+g3TazNi2xdGMZOSwXEPOcjQYciKlQEYyjNm9fbYJaYrjpLH80UhiRebErbX7JISdI2eQkj2LLp749Uj8pmDAM8irjn/O4q5IEMssiNtAIwJHhgxYnBrHkSdd9wgAyOBOM5pNm72BahhouUahHB50zFy9WWpEM/G3uunUyhWrjlp91LFr1q5YvnzJ0iWDg4OFQsFxnKcOUWtVrdZmZmYOHDgwtnts+/Ztmzdt2bFjx569e2QUJwOwQXdViDWHZwXaJe9A2uxthnOCOxyF1CFHrki3W3RoTSoJ75Gm+LQhDhB3TwUdaI9zK4k5QbK5DQB6/pC654TE8wCjgwcAUPvYyaRumQBiFmHUPjwsLsxsH6TRBoAlLU0QGDKtFQHZIt2SNYdnNUWR9nP2UCOcdq2CKczpxj6u7Uow3iWUuBDCtk3XdR3HFkJwLrTWSskokp7nNZst3/OT85RiONkAE+BYbt4enPP2GZgGoFZYSRsFT9UZMxlgqFoCrWSnOSYg0griRsGdNttaO2lbysjzvFg0k1ZxF/ROOg39hjzxvMGALv6IXzGEuG9MvJcSt2BNtDrGW4TYlmPIGbKOskFkBJoBZ5wrHRloR9rjzGRMhFErbRZD3QTQtpH1olrW7q0Gk4wJAY4XNf2oHrcj52D4MMchJcAhjAxmaNS97gJf1wmUyVyOIpRNk6drwVTG6AuV5+tWSuS8qCK4o0lCkvAYMYxDthoQtG43cY4PSUnwIAKliQh1O+ePgFSsuCEJUvwGeqKbnt+ZS9T9ikAzYPGiwLikM24Z35ahSmtEhqgRGIJGFJRsVrH44DiNmrRGQEVSA3EArSPOTamDSAUGs5ph1WBWw68oAkacCSEYzzp5AG4wC4HVAmZyN2VkQh1oLSMVak2gAYG3olreGVJUD2ULQYTa10gMmaKQMa4gwjjwFh9kpTWAjhsQEMUHLhEkCkN3IuFx5DSpFImNqPhkmUMSoX4zJJ43GB08kv7eGlRy+FJc9Y+kQLFOAQsmfB8rfa2IYXwSFkNkAIxpHVuFDAkJ4rQ7BqghBARFiog0kqIoFoxKhZo0KUTQipTSPhJXSoYYaqJIqziFBeJEvLiDODNCGSAyRREBITBFEQCC0ogY9z8FAACtIe73ER/qBxo0JL3TCdo7Ehjrj1g2tNOS20qiMzm/GRLwfMXU098BkbGOpEyiJ7FSYQDt80PbqgQBABmLEYl3rqDd7CTeO8FEtrXTVVjcJYgzAxDj2WOMM+SaZKQCzoRglibSJAE0RyM5JQkUIwbJXeI0AE2k46+Lt5DjBU4E1D4WDoF0mxuSSyDZnuuc2gjtbVWI05qSZ/+NGeJppvK3o64z+9pbUh3DN57cRKskWb0ICGxekyMQMug0b41vGJ/2mhTdxpvHCLpjH8fHtMVCRikZAzO/VTCfC6njg7eIYvGjDWEjcj+sxKdrEHUywuJZVxoAEhiS+abk6eiwcxNh/gTTDjc8TyTghQOjc6skygtxM9a2oRVT3LWYOqi044yI8RG4vG2oJZvkcdE7xvXo1PmKdnsyPKTdQydHD5OJagf9Md7OIYI4D0zHR9VJHQC0z2+Yt4DiExYoFkDdWznxz24YKAn/dVIDfysk4AUF4/C7YXzAaPtNVxsrFh9qH7NIZ5aTyvMEhTjW0u4k0/kVHVowETcmSxqVJcsTEXUsFuOJik3O9uImaOuDGFSKM1djayluVUBxKXnHS+jOicWOzGqP4tkDsc9/+l4g6tyT4qOZOq0AurkEk2MgkipygvZRyIBxH9g2JLHVTIisffR3/FHyDTDveh5GnS4QBPMCR8eFWQRE821VumR/21lAHV+cTHFc6B/fpQsGaMPwAiDxdI/wwhB2/UwM3nlfsQsSaB95HC/6Tq/Rrl4mHeaAhL/aHAKdvnKUsFEi//GQqZkXKvG5023xjoDx+XoA8Qnt0PbZ2nEliEN/iU/V9uO6xNILBwN0zdfviDqQtB85mdlD1HuH2jINAdriKlmHHS5oN98C6GYObEdoCLvniRI7oYNH0jGF4n/tkEFcTwXYLmqcH31bPRBLgiHQuff8zxeSfqdgPN1XtOcw5pWYDhVf2OYCaL/oUt7QpbHpECzbN2o7lAmYbaM6Mchi87SrAgige1qxrWWw3ZSZOqoEDgPjhaffAxjd3zVvcQG2O65TYhPh/BI/5HFx/g+x61aUMBAdnluP7Vq5xNTqklP4lNkHiC/ARM3j/K/bp1N2f+PvCobOd/yeqRuS5NsTJd7Rxe1xUed3T3OT7lex/k8kT2cNY5sFnoYSzkDWaS6byKnYQem6Qfvq3wP9/sHo/uqnRwUOFWIxJf5iW3g91+khatvK3WKG5pd7crp39zDo9w9DZzh/cMKuYXSzBnWmsdsX6ViUydtDJhEOuVW7src9u8+cPgZdV/1+AeimPwYwOvQUlTA/NW0kOr9u6xuK4/WdiSY6FFmCQ3rHdliw8+EfjA+eSn9UYDyVDvVXnmm0h/NVF4t0KfBDL4U/LBM8Lf2Rg9FN+Ax4PNPnMf3O7dEjdISO0BE6QkfoCB2hI3SEjtAROkJH6AgdoSP0vOk3bWd8hH5HdASIPzKKC+iOwPIHpHjyhRBw7bXXptPp53oGxhF6oSme+VQqddVVV/1f1AcM5RXI1LMAAAAASUVORK5CYII=" options:0];
        if (d) img = [[UIImage imageWithData:d scale:3.0] imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    });
    return img;
}

@interface ZUSTimePickerController : UIViewController
@property (nonatomic, strong) UIDatePicker *zusPicker;
@property (nonatomic, copy) void (^zusDone)(int minutes);
@property (nonatomic) int zusInitial;
@end

@implementation ZUSTimePickerController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Xong" style:UIBarButtonItemStyleDone target:self action:@selector(zus_doneTap)];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Huỷ" style:UIBarButtonItemStylePlain target:self action:@selector(zus_cancelTap)];
    UIDatePicker *dp = [[UIDatePicker alloc] initWithFrame:CGRectMake(0, 120, self.view.bounds.size.width, 200)];
    dp.datePickerMode = UIDatePickerModeTime;
    dp.preferredDatePickerStyle = UIDatePickerStyleWheels;
    dp.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    NSDateComponents *c = [[NSDateComponents alloc] init];
    c.hour = self.zusInitial / 60;
    c.minute = self.zusInitial % 60;
    dp.date = [[NSCalendar currentCalendar] dateFromComponents:c];
    [self.view addSubview:dp];
    self.zusPicker = dp;
}

- (void)zus_doneTap {
    NSDateComponents *c = [[NSCalendar currentCalendar] components:(NSCalendarUnitHour | NSCalendarUnitMinute) fromDate:self.zusPicker.date];
    if (self.zusDone) self.zusDone((int)(c.hour * 60 + c.minute));
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)zus_cancelTap {
    [self.navigationController popViewControllerAnimated:YES];
}

@end

static void ZUSSaveAvatarCover(UIViewController *fromVC);


// 1.4.9: nền riêng của từng bộ con giáp/cung hoàng đạo, vẽ lúc chạy
// (không thêm asset nào vào ZUSAssets.h): sao điểm nền theo hạt
// giống cố định của bộ; con giáp vẽ chữ biểu tượng mờ khổ lớn sau
// các thẻ, cung hoàng đạo vẽ đúng hình nối sao của chòm sao đó.
@interface ZUSZodiacBgView : UIView
@property (nonatomic, strong) UIColor *zusAccent;
@property (nonatomic) BOOL zusLight;
@property (nonatomic) int zusPreset;
@end

@implementation ZUSZodiacBgView
- (void)drawRect:(CGRect)rect {
    [super drawRect:rect];
    NSDictionary *info = ZUSZodiacInfo(self.zusPreset);
    if (!info) return;
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat W = rect.size.width, H = rect.size.height;
    UIColor *acc = self.zusAccent ?: [UIColor whiteColor];
    // Sao điểm nền — hạt giống cố định theo bộ, mở lần nào cũng vậy.
    unsigned seed = (unsigned)(self.zusPreset * 7919 + 13);
    for (int i = 0; i < 90; i++) {
        seed = seed * 1103515245u + 12345u;
        CGFloat x = ((seed >> 16) % 1000) / 1000.0 * W;
        seed = seed * 1103515245u + 12345u;
        CGFloat y = ((seed >> 16) % 1000) / 1000.0 * H;
        seed = seed * 1103515245u + 12345u;
        CGFloat a = 0.10 + (((seed >> 16) % 100) / 100.0) * (self.zusLight ? 0.25 : 0.30);
        CGFloat r = (CGFloat)((seed >> 16) % 2) + 1.0;
        [[acc colorWithAlphaComponent:a] setFill];
        CGContextFillEllipseInRect(ctx, CGRectMake(x - r, y - r, r * 2, r * 2));
    }
    if (self.zusPreset <= 15) {
        // Con giáp: chữ biểu tượng mờ khổ lớn (như minh hoạ Mùi).
        NSString *sym = info[@"sym"];
        UIFont *f = [UIFont systemFontOfSize:W * 0.92];
        NSDictionary *at = @{NSFontAttributeName: f, NSForegroundColorAttributeName: [acc colorWithAlphaComponent:self.zusLight ? 0.13 : 0.10]};
        CGSize sz = [sym sizeWithAttributes:at];
        [sym drawAtPoint:CGPointMake((W - sz.width) / 2, H * 0.14) withAttributes:at];
    } else {
        // Cung hoàng đạo: hình nối sao của chòm (như minh hoạ Song Tử).
        NSDictionary *con = ZUSConstellation(self.zusPreset);
        if (!con) return;
        NSArray *pts = con[@"pts"];
        NSArray *lns = con[@"lines"];
        NSArray *big = con[@"big"];
        CGFloat S = W * 0.94, ox = (W - S) / 2, oy = H * 0.09;
        CGContextSetLineWidth(ctx, 1.5);
        [[acc colorWithAlphaComponent:0.25] setStroke];
        for (NSArray *ln in lns) {
            CGPoint p1 = [pts[(NSUInteger)[ln[0] intValue]] CGPointValue];
            CGPoint p2 = [pts[(NSUInteger)[ln[1] intValue]] CGPointValue];
            CGContextMoveToPoint(ctx, ox + p1.x * S, oy + p1.y * S);
            CGContextAddLineToPoint(ctx, ox + p2.x * S, oy + p2.y * S);
            CGContextStrokePath(ctx);
        }
        for (NSUInteger i = 0; i < pts.count; i++) {
            CGPoint p = [pts[i] CGPointValue];
            CGFloat cx = ox + p.x * S, cy = oy + p.y * S;
            CGFloat r = [big containsObject:@(i)] ? 3.4 : 2.0;
            [[acc colorWithAlphaComponent:0.14] setFill];
            CGContextFillEllipseInRect(ctx, CGRectMake(cx - r * 3, cy - r * 3, r * 6, r * 6));
            [[UIColor colorWithWhite:1.0 alpha:0.55] setFill];
            CGContextFillEllipseInRect(ctx, CGRectMake(cx - r, cy - r, r * 2, r * 2));
        }
    }
}
@end

@interface ZUSSettingsController : UIViewController <UITableViewDataSource, UITableViewDelegate, UIColorPickerViewControllerDelegate>
@property (nonatomic, strong) UITableView *zusTV;
@property (nonatomic, strong) UIImageView *zusBgView;
@property (nonatomic, strong) ZUSZodiacBgView *zusZodiacView;
@property (nonatomic) BOOL zusGiapOpen;
@property (nonatomic) BOOL zusCungOpen;
@property (nonatomic, strong) UIView *zusTabBar;
@property (nonatomic, strong) NSArray *zusTabBtns;
@property (nonatomic) NSInteger zusTab;
@property (nonatomic, strong) NSArray *zusSecs;
@property (nonatomic, strong) NSDictionary *zusTheme;
@property (nonatomic, strong) NSString *zusColorKey;
@property (nonatomic, strong) UIView *zusTabHeader;
@property (nonatomic) CGFloat zusTabHeaderW;
@end

// 1.4.19: khai báo trước — hàm kẹp tâm nút mắt vào vùng an toàn
// (định nghĩa ở vùng nút mắt phía dưới; dòng Đặt lại trong bảng
// của controller này có dùng).
static CGPoint ZUSEyeClampCenter(CGPoint c, UIView *host);

// 1.3.9: chấm màu tròn cho dòng chọn bộ màu / màu tự chọn.
static UIImage *ZUSSwatchImage(UIColor *c) {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(28, 28), NO, 0);
    UIBezierPath *p = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(1.5, 1.5, 25, 25)];
    [(c ?: [UIColor grayColor]) setFill];
    [p fill];
    [[UIColor colorWithWhite:1.0 alpha:0.35] setStroke];
    p.lineWidth = 1.5;
    [p stroke];
    UIImage *im = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return im;
}

// 1.4.9: icon riêng của từng bộ con giáp/cung hoàng đạo — vòng tròn
// nhuộm nhạt theo màu nhấn + ký hiệu của bộ đó (đúng minh hoạ anh
// duyệt; 24 bộ là 24 ký hiệu khác nhau, không bộ nào trùng bộ nào).
static UIImage *ZUSZodiacIcon(int preset) {
    static NSMutableDictionary *cache = nil;
    if (!cache) cache = [NSMutableDictionary dictionary];
    NSNumber *key = @(preset);
    if (cache[key]) return cache[key];
    NSDictionary *info = ZUSZodiacInfo(preset);
    if (!info) return nil;
    UIColor *acc = ZUSColorFromHex(info[@"accent"], [UIColor grayColor]);
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(30, 30), NO, 0);
    UIBezierPath *p = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(1.5, 1.5, 27, 27)];
    [ZUSBlendColor(acc, [UIColor whiteColor], 0.82) setFill];
    [p fill];
    NSString *sym = info[@"sym"];
    NSDictionary *at = @{NSFontAttributeName: [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold],
                         NSForegroundColorAttributeName: ZUSBlendColor(acc, [UIColor blackColor], 0.18)};
    CGSize sz = [sym sizeWithAttributes:at];
    [sym drawAtPoint:CGPointMake((30 - sz.width) / 2, (30 - sz.height) / 2) withAttributes:at];
    UIImage *im = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    if (im) cache[key] = im;
    return im;
}

// 1.4.0: orb hero cắt lấy phần GIỮA của icon chính — chữ ZUS phủ đầy
// vòng tròn như mẫu xem trước anh duyệt (bản cũ để nguyên quả cầu nên
// chữ nhỏ, viền kính chiếm chỗ). Cắt một lần rồi lưu tĩnh.
static UIImage *ZUSOrbHeroImage(void) {
    static UIImage *cached = nil;
    if (cached) return cached;
    UIImage *full = ZUSAssetImage(@"orb");
    CGImageRef cg = full.CGImage;
    if (!cg) { cached = full; return cached; }
    CGFloat w = CGImageGetWidth(cg), h = CGImageGetHeight(cg);
    CGImageRef crop = CGImageCreateWithImageInRect(cg, CGRectMake(w / 4.0, h / 4.0, w / 2.0, h / 2.0));
    if (!crop) { cached = full; return cached; }
    cached = [UIImage imageWithCGImage:crop scale:full.scale orientation:full.imageOrientation];
    CGImageRelease(crop);
    return cached;
}

// ---------------- 1.4.1: Xem nhật ký + Báo cáo lỗi ----------------
// Mục đích (anh chốt 2026-11-27): báo lỗi cho nhanh — khỏi đào Filza /
// Cài đặt → Phân tích. Trang nhật ký hiện ~300KB CUỐI của ZUS.log (file
// từng dài 100 nghìn dòng, nạp hết là treo), nút Chia sẻ gửi TRỌN file
// gốc. Xoá log an toàn vì ZUSLog mở file ghi nối tiếp từng dòng rồi
// đóng ngay. Trang báo cáo lỗi quét thư mục CrashReporter tìm file
// Zalo*.ips mới nhất, chạm là chia sẻ; MỖI lượt quét đều ghi kết quả
// vào ZUS.log để biết thư mục có đọc được từ trong Zalo hay không.
@interface ZUSLogViewController : UIViewController
@end

@implementation ZUSLogViewController {
    UITextView *_tv;
    NSString *_path;
}

- (NSString *)zus_resolvedLogPath {
    if (gLogPath.length) return gLogPath;
    NSString *docs = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    return [docs stringByAppendingPathComponent:@"ZUS.log"];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Nhật ký ZUS";
    _path = [self zus_resolvedLogPath];
    NSDictionary *t = ZUSTheme();
    self.view.backgroundColor = t[@"bg"];
    _tv = [[UITextView alloc] initWithFrame:self.view.bounds];
    _tv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    _tv.editable = NO;
    _tv.backgroundColor = [UIColor clearColor];
    _tv.textColor = t[@"text"];
    UIFont *mf = [UIFont fontWithName:@"Menlo" size:11];
    _tv.font = mf ?: [UIFont systemFontOfSize:11];
    [self.view addSubview:_tv];
    UIBarButtonItem *share = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAction target:self action:@selector(zus_shareLog:)];
    UIBarButtonItem *refresh = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(zus_reloadLog)];
    UIBarButtonItem *trash = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemTrash target:self action:@selector(zus_clearLog)];
    self.navigationItem.rightBarButtonItems = @[trash, share, refresh];
    [self zus_reloadLog];
}

- (void)zus_reloadLog {
    NSData *d = [NSData dataWithContentsOfFile:_path];
    if (!d.length) {
        _tv.text = @"Chưa có file nhật ký.\n\nBật \"Ghi log gỡ lỗi\" trong bảng ZUS rồi dùng Zalo một lúc — log sẽ tự ghi vào file ZUS.log, quay lại đây bấm Làm mới là thấy.";
        return;
    }
    NSUInteger maxB = 300 * 1024;
    BOOL cut = d.length > maxB;
    if (cut) d = [d subdataWithRange:NSMakeRange(d.length - maxB, maxB)];
    NSString *s = [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding];
    if (!s) s = [[NSString alloc] initWithData:d encoding:NSISOLatin1StringEncoding];
    if (!s) s = @"";
    if (cut) {
        NSRange nl = [s rangeOfString:@"\n"];
        if (nl.location != NSNotFound && nl.location < 1024) s = [s substringFromIndex:nl.location + 1];
        s = [NSString stringWithFormat:@"… (chỉ hiện ~300KB cuối — bấm nút Chia sẻ để gửi TRỌN file)\n\n%@", s];
    }
    _tv.text = s;
    [self.view layoutIfNeeded];
    if (_tv.text.length > 1) [_tv scrollRangeToVisible:NSMakeRange(_tv.text.length - 1, 1)];
}

- (void)zus_shareLog:(UIBarButtonItem *)sender {
    if (![[NSFileManager defaultManager] fileExistsAtPath:_path]) { [self zus_reloadLog]; return; }
    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:@[[NSURL fileURLWithPath:_path]] applicationActivities:nil];
    av.popoverPresentationController.barButtonItem = sender;
    [self presentViewController:av animated:YES completion:nil];
}

- (void)zus_clearLog {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Xoá nhật ký?" message:@"Toàn bộ file ZUS.log sẽ bị xoá trắng. Log mới sẽ ghi lại từ lần dùng Zalo tiếp theo." preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    [a addAction:[UIAlertAction actionWithTitle:@"Xoá" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *act) {
        [@"" writeToFile:_path atomically:YES encoding:NSUTF8StringEncoding error:nil];
        ZUSLog(@"nhật ký: đã xoá trắng file log từ trang Xem nhật ký");
        [self zus_reloadLog];
    }]];
    [self presentViewController:a animated:YES completion:nil];
}
@end

@interface ZUSCrashListController : UITableViewController
@property (nonatomic, strong) NSArray *zusFiles;
@end

@implementation ZUSCrashListController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Báo cáo lỗi";
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(zus_rescan)];
    [self zus_rescan];
}

- (void)zus_rescan {
    NSFileManager *fm = [NSFileManager defaultManager];
    NSArray *dirs = @[@"/var/mobile/Library/Logs/CrashReporter", @"/Library/Logs/CrashReporter"];
    NSMutableArray *found = [NSMutableArray array];
    for (NSString *dir in dirs) {
        NSError *err = nil;
        NSArray *items = [fm contentsOfDirectoryAtPath:dir error:&err];
        NSUInteger matched = 0;
        for (NSString *name in items) {
            NSString *low = [name lowercaseString];
            if ([low containsString:@"zalo"] && [[low pathExtension] isEqualToString:@"ips"]) {
                [found addObject:[dir stringByAppendingPathComponent:name]];
                matched++;
            }
        }
        ZUSLog(@"báo cáo lỗi: thư mục %@ — %@, %lu mục, khớp %lu file Zalo (.ips)", dir,
               items ? @"đọc được" : [NSString stringWithFormat:@"KHÔNG đọc được (%@)", err.localizedDescription ?: @"không rõ"],
               (unsigned long)items.count, (unsigned long)matched);
    }
    [found sortUsingComparator:^NSComparisonResult(NSString *a, NSString *b) {
        NSDate *da = [fm attributesOfItemAtPath:a error:nil][NSFileModificationDate] ?: [NSDate distantPast];
        NSDate *db = [fm attributesOfItemAtPath:b error:nil][NSFileModificationDate] ?: [NSDate distantPast];
        return [db compare:da];
    }];
    if (found.count > 40) found = [[found subarrayWithRange:NSMakeRange(0, 40)] mutableCopy];
    self.zusFiles = found;
    [self.tableView reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.zusFiles.count ? (NSInteger)self.zusFiles.count : 1;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return self.zusFiles.count ? @"Chạm vào một báo cáo để chia sẻ — gửi thẳng file .ips qua khung chat cho em." : nil;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    if (!self.zusFiles.count) {
        cell.textLabel.text = @"Chưa thấy báo cáo lỗi nào của Zalo. Nếu Zalo vừa văng, đợi vài giây rồi bấm nút Làm mới ở góc phải. Lượt quét đã ghi vào ZUS.log — thư mục được quét: /var/mobile/Library/Logs/CrashReporter.";
        cell.textLabel.numberOfLines = 0;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        return cell;
    }
    NSString *path = self.zusFiles[(NSUInteger)indexPath.row];
    cell.textLabel.text = [path lastPathComponent];
    cell.textLabel.numberOfLines = 2;
    NSDictionary *at = [[NSFileManager defaultManager] attributesOfItemAtPath:path error:nil];
    NSDate *md = at[NSFileModificationDate];
    unsigned long long sz = [at[NSFileSize] unsignedLongLongValue];
    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    df.dateFormat = @"dd/MM/yyyy HH:mm";
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ • %.0f KB", md ? [df stringFromDate:md] : @"—", sz / 1024.0];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (!self.zusFiles.count) return;
    NSString *path = self.zusFiles[(NSUInteger)indexPath.row];
    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:@[[NSURL fileURLWithPath:path]] applicationActivities:nil];
    av.popoverPresentationController.sourceView = [tableView cellForRowAtIndexPath:indexPath];
    [self presentViewController:av animated:YES completion:nil];
}
@end

// 1.4.37: trạng thái "bảng ZUS đang hiện" — chốt chặn
// vụ bảng TỰ KÍCH HOẠT ở 1.4.36: bảng đang mở mà tai
// nghe ấn-giữ ở lớp cửa sổ vẫn NHẬN các chạm ngay trên
// bảng (điểm (140,781) và (333,761) trong log — trúng
// dải thanh tab) rồi hiện bảng LẦN HAI từ
// InboxViewController trong khi bản đầu còn chưa đóng
// → bảng "nhảy sai chỗ, tắt không được", anh phải
// thoát app. Cờ này: ZUSPresentPanel bật khi hiện
// bảng, viewDidDisappear của bảng tự tắt khi bảng
// đóng thật; bộ lọc chạm của ấn-giữ tab và mọi đường
// mở bảng đều phải nhìn cờ trước. Gốc view của bảng
// (view của nav bao bảng) giữ yếu để bộ lọc chạm còn
// đối chiếu được cây view của cái chạm.
static BOOL gZUSPanelUp = NO;
static __weak UIView *gZUSPanelRootView = nil;
static int gZUSPanelRejectLog = 0;

// 1.4.48: khai báo trước — hẹn áp lại mờ
// trên các ô danh sách đang hiện (định
// nghĩa ở khối mờ danh sách bên dưới);
// công tắc "Làm mờ đoạn này" của bảng gọi
// ngay sau khi ghi chỉ định để mờ ăn liền.
static void ZUSListScheduleVisibleReapply(void);

@implementation ZUSSettingsController

- (void)viewDidLoad {
    [super viewDidLoad];
    ZUSLog(@"bảng ZUS: đã nạp giao diện bảng (viewDidLoad) — bảng đang hiện");
    ZUSLoadPrefs();
    self.title = @"ZUS";
    self.zusTheme = ZUSTheme();
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Xong" style:UIBarButtonItemStyleDone target:self action:@selector(zu_done)];
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    if (self.navigationController) self.navigationController.navigationBar.prefersLargeTitles = NO;
    // 1.3.5: nền cinematic toàn bảng (chỉ hiện ở bộ màu Tối/Cinematic —
    // các bộ màu khác giữ nền phẳng như cũ).
    ZUSLog(@"bảng ZUS: bước 0/3 — dựng nền + thanh tab + bảng");
    UIImageView *bgv = [[UIImageView alloc] initWithImage:ZUSAssetImage(@"bg")];
    bgv.contentMode = UIViewContentModeScaleAspectFill;
    bgv.clipsToBounds = YES;
    bgv.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:bgv];
    self.zusBgView = bgv;
    // 1.4.9: nền con giáp/cung hoàng đạo — nằm trên nền cinematic,
    // dưới thanh tab + bảng; zu_applyTheme bật/tắt theo preset.
    ZUSZodiacBgView *zv = [[ZUSZodiacBgView alloc] initWithFrame:CGRectZero];
    zv.backgroundColor = [UIColor clearColor];
    zv.userInteractionEnabled = NO;
    zv.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:zv];
    self.zusZodiacView = zv;
    // 1.3.5: thanh tab DƯỚI đáy theo mẫu cinematic đã duyệt: icon kính +
    // nhãn dưới, tab đang chọn sáng viền accent.
    UIView *bar = [[UIView alloc] initWithFrame:CGRectZero];
    // 1.3.9: kính mờ THẬT (blur) sau thanh tab — zu_applyTheme bật/tắt
    // theo bộ màu. Blur gắn vào bar TRƯỚC khi kích hoạt ràng buộc của nó
    // (đúng thứ tự addSubview → activateConstraints).
    UIVisualEffectView *barBlur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
    barBlur.tag = 43;
    barBlur.translatesAutoresizingMaskIntoConstraints = NO;
    [bar addSubview:barBlur];
    [NSLayoutConstraint activateConstraints:@[
        [barBlur.topAnchor constraintEqualToAnchor:bar.topAnchor],
        [barBlur.bottomAnchor constraintEqualToAnchor:bar.bottomAnchor],
        [barBlur.leadingAnchor constraintEqualToAnchor:bar.leadingAnchor],
        [barBlur.trailingAnchor constraintEqualToAnchor:bar.trailingAnchor],
    ]];
    bar.translatesAutoresizingMaskIntoConstraints = NO;
    NSArray *titles = @[@"Tổng quan", @"Riêng tư", @"Dữ liệu", @"Cá nhân hoá"];
    NSArray *icons = @[@"tab0", @"tab1", @"tab2", @"tab3"];
    NSMutableArray *btns = [NSMutableArray array];
    UIButton *prevBtn = nil;
    for (int i = 0; i < 4; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.tag = i;
        b.translatesAutoresizingMaskIntoConstraints = NO;
        UIImageView *iv = [[UIImageView alloc] initWithImage:ZUSAssetImage(icons[(NSUInteger)i])];
        iv.tag = 41;
        iv.contentMode = UIViewContentModeScaleAspectFit;
        iv.clipsToBounds = NO;
        iv.layer.cornerRadius = 9;
        iv.translatesAutoresizingMaskIntoConstraints = NO;
        [b addSubview:iv];
        UILabel *lb = [[UILabel alloc] initWithFrame:CGRectZero];
        lb.tag = 42;
        lb.text = titles[(NSUInteger)i];
        lb.font = [UIFont systemFontOfSize:10.5 weight:UIFontWeightSemibold];
        lb.textAlignment = NSTextAlignmentCenter;
        lb.translatesAutoresizingMaskIntoConstraints = NO;
        [b addSubview:lb];
        // 1.3.8: PHẢI gắn nút vào thanh TRƯỚC khi kích hoạt ràng buộc —
        // 1.3.5–1.3.7 kích hoạt ràng buộc tới `bar` khi nút chưa nằm trong
        // hệ phân cấp của bar, iOS ném NSGenericException "Unable to
        // install constraint on view" làm Zalo văng ngay khi mở bảng
        // (log 1.3.7 dừng đúng giữa viewDidLoad, trước dòng bước 1/3).
        [bar addSubview:b];
        [NSLayoutConstraint activateConstraints:@[
            [iv.topAnchor constraintEqualToAnchor:b.topAnchor constant:6],
            [iv.centerXAnchor constraintEqualToAnchor:b.centerXAnchor],
            [iv.widthAnchor constraintEqualToConstant:30],
            [iv.heightAnchor constraintEqualToConstant:30],
            [lb.topAnchor constraintEqualToAnchor:iv.bottomAnchor constant:3],
            [lb.leadingAnchor constraintEqualToAnchor:b.leadingAnchor constant:2],
            [lb.trailingAnchor constraintEqualToAnchor:b.trailingAnchor constant:-2],
            [b.topAnchor constraintEqualToAnchor:bar.topAnchor],
            [b.bottomAnchor constraintEqualToAnchor:bar.bottomAnchor],
            [b.widthAnchor constraintEqualToAnchor:bar.widthAnchor multiplier:0.25],
            [b.leadingAnchor constraintEqualToAnchor:prevBtn ? prevBtn.trailingAnchor : bar.leadingAnchor],
        ]];
        [b addTarget:self action:@selector(zu_tabTap:) forControlEvents:UIControlEventTouchUpInside];
        [btns addObject:b];
        prevBtn = b;
    }
    [self.view addSubview:bar];
    self.zusTabBar = bar;
    self.zusTabBtns = btns;
    UITableView *tv = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    tv.translatesAutoresizingMaskIntoConstraints = NO;
    tv.dataSource = self;
    tv.delegate = self;
    tv.backgroundColor = [UIColor clearColor];
    // 1.4.0: chiều cao dòng TỰ GIÃN theo nội dung — tiêu đề dài thì
    // xuống dòng, dòng cao thêm, không ô nào bị lọt/tràn khung. Ghim rõ
    // rowHeight + estimatedRowHeight để cơ chế tự giãn chạy chắc.
    tv.rowHeight = UITableViewAutomaticDimension;
    tv.estimatedRowHeight = 64;
    [self.view addSubview:tv];
    self.zusTV = tv;
    [NSLayoutConstraint activateConstraints:@[
        [bgv.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [bgv.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [bgv.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [bgv.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [zv.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [zv.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [zv.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [zv.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [bar.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor],
        [bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [bar.heightAnchor constraintEqualToConstant:64],
        [tv.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [tv.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [tv.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [tv.bottomAnchor constraintEqualToAnchor:bar.topAnchor],
    ]];
    ZUSLog(@"bảng ZUS: bước 0/3 xong — nền + thanh tab + bảng đã dựng");
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(zu_refresh) name:@"ZUSLicenseChanged" object:nil];
    [self zus_updateLicenseVeil];
    // 1.3.7 chẩn đoán văng khi mở bảng (1.3.6): đánh dấu từng bước + bắt
    // ngoại lệ ghi log, để nếu còn văng thì log chỉ đích danh bước/lỗi.
    ZUSLog(@"bảng ZUS: bước 1/3 — dựng mô hình (zu_rebuild)");
    @try { [self zu_rebuild]; }
    @catch (NSException *ex) { ZUSLog(@"bảng ZUS: NGOẠI LỆ ở zu_rebuild: %@ — %@", ex.name, ex.reason); }
    ZUSLog(@"bảng ZUS: bước 2/3 — áp giao diện (zu_applyTheme)");
    @try { [self zu_applyTheme]; }
    @catch (NSException *ex) { ZUSLog(@"bảng ZUS: NGOẠI LỆ ở zu_applyTheme: %@ — %@", ex.name, ex.reason); }
    ZUSLog(@"bảng ZUS: bước 3/3 — viewDidLoad hoàn tất, chờ dựng ô");
}

- (void)zu_done {
    // 1.4.37: đóng bảng từ nay CÓ log (bản cũ đóng
    // không ghi gì — thiếu dữ kiện chẩn đoán).
    ZUSLog(@"bảng ZUS: đã đóng bảng (nút Xong)");
    [self dismissViewControllerAnimated:YES completion:nil];
}

// 1.4.37: điểm tắt cờ "bảng đang hiện" — chỉ tắt khi
// view đã RỜI cửa sổ (bảng bị đóng thật). Bảng bị
// trang con của chính nó đẩy che (mở xem nhật ký /
// báo cáo lỗi...) thì view vẫn nằm trong cửa sổ, cờ
// phải giữ nguyên; lúc quay lại, viewDidAppear của
// bảng tự bật cờ lại.
- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    if (!self.view.window) {
        if (gZUSPanelUp) ZUSLog(@"bảng ZUS: đã đóng bảng");
        gZUSPanelUp = NO;
        gZUSPanelRootView = nil;
    }
}

- (void)zu_tabTap:(UIButton *)sender {
    self.zusTab = sender.tag;
    @try {
        [self zu_rebuild];
        [self zu_applyTheme];
        [self.zusTV reloadData];
        if (self.zusTV.numberOfSections > 0) [self.zusTV scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:0 inSection:0] atScrollPosition:UITableViewScrollPositionTop animated:NO];
    } @catch (NSException *ex) {
        ZUSLog(@"bảng ZUS: NGOẠI LỆ khi chuyển tab %ld: %@ — %@", (long)sender.tag, ex.name, ex.reason);
    }
}

- (void)zu_applyTheme {
    NSDictionary *t = self.zusTheme;
    BOOL cine = [t[@"preset"] intValue] == 0;
    self.zusBgView.hidden = !cine;
    // 1.4.9: nền riêng của 24 bộ con giáp/cung hoàng đạo.
    int zpreset = [t[@"preset"] intValue];
    BOOL zod = (zpreset >= 4 && zpreset <= 27);
    self.zusZodiacView.hidden = !zod;
    if (zod) {
        self.zusZodiacView.zusPreset = zpreset;
        self.zusZodiacView.zusAccent = t[@"accent"];
        self.zusZodiacView.zusLight = [ZUSZodiacInfo(zpreset)[@"light"] boolValue];
        [self.zusZodiacView setNeedsDisplay];
    }
    self.view.backgroundColor = cine ? [UIColor colorWithRed:0.02 green:0.03 blue:0.08 alpha:1.0] : t[@"bg"];
    self.zusTabBar.backgroundColor = cine ? [UIColor colorWithWhite:0.0 alpha:0.15] : t[@"bg"];
    [self.zusTabBar viewWithTag:43].hidden = !cine;
    self.zusTV.backgroundColor = [UIColor clearColor];
    self.zusTV.separatorColor = cine ? [UIColor colorWithWhite:1.0 alpha:0.10] : [UIColor separatorColor];
    for (UIButton *b in self.zusTabBtns) {
        BOOL sel = (b.tag == self.zusTab);
        UIImageView *iv = (UIImageView *)[b viewWithTag:41];
        UILabel *lb = (UILabel *)[b viewWithTag:42];
        iv.layer.borderWidth = sel ? 1.5 : 0.0;
        iv.layer.borderColor = ((UIColor *)t[@"accent"]).CGColor;
        // 1.4.0: tab đang chọn phát sáng neon quanh icon (mạnh hơn).
        iv.layer.shadowColor = ((UIColor *)t[@"accent"]).CGColor;
        iv.layer.shadowRadius = (cine && sel) ? 11 : 0;
        iv.layer.shadowOpacity = (cine && sel) ? 0.95 : 0.0;
        iv.layer.shadowOffset = CGSizeZero;
        iv.alpha = sel ? 1.0 : 0.55;
        lb.textColor = sel ? t[@"accent"] : [t[@"text"] colorWithAlphaComponent:0.55];
    }
    UINavigationBar *nb = self.navigationController.navigationBar;
    nb.barTintColor = t[@"bar"];
    nb.tintColor = t[@"accent"];
    nb.titleTextAttributes = @{NSForegroundColorAttributeName: t[@"barText"]};
    [self zu_updateTabHeader];
    // 1.4.8: chữ/số trên thanh trạng thái phải theo độ sáng của theme.
    [self setNeedsStatusBarAppearanceUpdate];
    [self.navigationController setNeedsStatusBarAppearanceUpdate];
}

// 1.4.8: trước bản này bảng KHÔNG hề khai kiểu thanh trạng thái nên
// chữ/số giữ màu tối của hệ thống; gặp theme Tối (nền xanh đen phủ lên
// tận vùng trạng thái) là chữ tối chìm vào nền tối — cả hàng trạng
// thái "biến mất" như anh báo. Nay: nền theme tối → chữ trắng, nền
// sáng → chữ đen, tính từ chính màu nền của theme đang áp.
- (UIStatusBarStyle)preferredStatusBarStyle {
    NSDictionary *t = self.zusTheme ?: ZUSTheme();
    UIColor *bg = ([t[@"preset"] intValue] == 0)
        ? [UIColor colorWithRed:0.02 green:0.03 blue:0.08 alpha:1.0] : t[@"bg"];
    CGFloat r = 0, g = 0, b = 0, a = 0;
    [bg getRed:&r green:&g blue:&b alpha:&a];
    CGFloat lum = 0.299 * r + 0.587 * g + 0.114 * b;
    return lum > 0.6 ? UIStatusBarStyleDarkContent : UIStatusBarStyleLightContent;
}

// 1.4.0: đầu trang lớn ở đầu 3 tab Riêng tư / Dữ liệu / Cá nhân hoá
// theo mẫu xem trước anh duyệt: icon tab 68pt phát sáng neon + tiêu đề
// lớn (Riêng tư có thêm dòng phụ). Tab Tổng quan dùng ô hero sẵn có nên
// không gắn đầu trang. Dựng bằng FRAME (không ràng buộc — tránh hẳn lỗi
// thứ tự addSubview/activateConstraints của 1.3.5) và dựng lại khi bề
// rộng bảng đổi qua viewDidLayoutSubviews.
- (void)zu_updateTabHeader {
    if (!self.zusTV) return;
    NSDictionary *t = self.zusTheme ?: ZUSTheme();
    NSInteger tab = self.zusTab;
    if (tab <= 0 || tab > 3) {
        if (self.zusTV.tableHeaderView) self.zusTV.tableHeaderView = nil;
        self.zusTabHeader = nil;
        return;
    }
    NSArray *cfgs = @[ @[@"tab1", @"Riêng tư", @"ZUS · Bảng điều khiển quyền riêng tư"],
                       @[@"tab2", @"Dữ liệu", @""],
                       @[@"tab3", @"Cá nhân hoá", @""] ];
    NSArray *cfg = cfgs[(NSUInteger)(tab - 1)];
    CGFloat w = self.zusTV.bounds.size.width;
    if (w < 10) w = self.view.bounds.size.width;
    if (w < 10) w = 390;
    BOOL cine = [t[@"preset"] intValue] == 0;
    UIView *hv = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 96)];
    UIImageView *iv = [[UIImageView alloc] initWithImage:ZUSAssetImage(cfg[0])];
    iv.frame = CGRectMake(32, 14, 68, 68);
    iv.contentMode = UIViewContentModeScaleAspectFit;
    iv.layer.shadowColor = ((UIColor *)t[@"accent"]).CGColor;
    iv.layer.shadowRadius = cine ? 13 : 0;
    iv.layer.shadowOpacity = cine ? 0.95 : 0.0;
    iv.layer.shadowOffset = CGSizeZero;
    [hv addSubview:iv];
    BOOL hasSub = [cfg[2] length] > 0;
    UILabel *ttl = [[UILabel alloc] initWithFrame:CGRectMake(116, hasSub ? 20 : 30, w - 132, 38)];
    ttl.text = cfg[1];
    ttl.font = [UIFont systemFontOfSize:29 weight:UIFontWeightBold];
    ttl.textColor = t[@"text"];
    [hv addSubview:ttl];
    if (hasSub) {
        UILabel *sub = [[UILabel alloc] initWithFrame:CGRectMake(116, 58, w - 132, 20)];
        sub.text = cfg[2];
        sub.font = [UIFont systemFontOfSize:13.5];
        sub.textColor = [t[@"text"] colorWithAlphaComponent:0.7];
        [hv addSubview:sub];
    }
    self.zusTV.tableHeaderView = hv;
    self.zusTabHeader = hv;
    self.zusTabHeaderW = w;
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (self.zusTabHeader) {
        CGFloat w = self.zusTV.bounds.size.width;
        CGFloat diff = w - self.zusTabHeaderW;
        if (diff > 1.0 || diff < -1.0) [self zu_updateTabHeader];
    }
}

- (void)zu_refresh {
    ZUSLoadPrefs();
    self.zusTheme = ZUSTheme();
    [self zu_rebuild];
    [self zu_applyTheme];
    [self.zusTV reloadData];
    [self zus_updateLicenseVeil];
}

- (NSDictionary *)zu_rowAt:(NSIndexPath *)ip {
    return self.zusSecs[(NSUInteger)ip.section][@"rows"][(NSUInteger)ip.row];
}

// Dựng mô hình bảng theo tab đang chọn. Mỗi dòng là một dict: kind +
// title + các trường riêng (key/def cho switch, cat cho tristate,
// act cho action, preset cho radio, colkey cho color, minkey cho time).
- (void)zu_rebuild {
    NSMutableArray *secs = [NSMutableArray array];
    if (self.zusTab == 0) {
        [secs addObject:@{@"header": @"", @"rows": @[
            @{@"kind": @"hero"},
        ]}];
        {
            long total = gBlockedRead + gBlockedTyping + gBlockedDelivered + gBlockedRecall;
            NSString *sum = [NSString stringWithFormat:@"Đã chặn phiên này: %ld (đã xem %ld • đang nhập %ld • đã nhận %ld • thu hồi %ld)", total, gBlockedRead, gBlockedTyping, gBlockedDelivered, gBlockedRecall];
            NSString *lic = gLicensed ? [NSString stringWithFormat:@"Bản quyền: ĐÃ kích hoạt — %@", gLicenseName] : @"Bản quyền: CHƯA kích hoạt — mọi tính năng đang tắt";
            [secs addObject:@{@"header": @"Tổng quan", @"rows": @[
                @{@"kind": @"info", @"title": sum},
                @{@"kind": @"info", @"title": lic},
            ]}];
        }
        [secs addObject:@{@"header": @"Đã chặn phiên này", @"rows": @[
            @{@"kind": @"stats"},
        ]}];
        NSDateFormatter *df = [[NSDateFormatter alloc] init];
        df.dateFormat = @"yyyy-MM-dd";
        NSString *today = [df stringFromDate:[NSDate date]];
        NSMutableArray *jrows = [NSMutableArray array];
        for (NSString *tid in gJournal) {
            NSDictionary *e = gJournal[tid];
            if (![e[@"day"] isEqualToString:today]) continue;
            NSString *detail = [NSString stringWithFormat:@"đã xem %@ • đang nhập %@ • đã nhận %@ • thu hồi %@", e[@"seen"] ?: @0, e[@"typing"] ?: @0, e[@"delivered"] ?: @0, e[@"recall"] ?: @0];
            [jrows addObject:@{@"kind": @"journal", @"title": [e[@"name"] length] ? e[@"name"] : tid, @"detail": detail, @"total": @([e[@"seen"] intValue] + [e[@"typing"] intValue] + [e[@"delivered"] intValue] + [e[@"recall"] intValue])}];
        }
        if (!jrows.count) [jrows addObject:@{@"kind": @"info", @"title": @"Hôm nay chưa ghi được lần chặn nào theo đoạn chat (cần trích được mã đoạn chat)."}];
        [secs addObject:@{@"header": @"Nhật ký chặn hôm nay — theo đoạn chat", @"rows": jrows}];
    } else if (self.zusTab == 1) {
        [secs addObject:@{@"header": @"Công tắc chính", @"rows": @[
            @{@"kind": @"switch", @"title": @"Bật ZUS", @"key": ZUS_KEY_ENABLED, @"def": @YES, @"icon": @"shield"},
            @{@"kind": @"switch", @"title": @"Chặn “đã xem” khi đọc tin", @"key": ZUS_KEY_UNSEEN, @"def": @YES, @"icon": @"eye"},
            @{@"kind": @"switch", @"title": @"Chặn “đã nhận”", @"key": ZUS_KEY_DELIVERED, @"def": @YES, @"icon": @"delivered"},
            @{@"kind": @"switch", @"title": @"Tắt “đang nhập...”", @"key": ZUS_KEY_TYPING, @"def": @YES, @"icon": @"typing"},
            @{@"kind": @"switch", @"title": @"Chống thu hồi tin nhắn", @"key": ZUS_KEY_ANTIRECALL, @"def": @YES, @"icon": @"recall"},
        ]}];
        NSMutableDictionary *perSec = [NSMutableDictionary dictionary];
        if (gZUSCurrentThreadID.length) {
            perSec[@"header"] = gZUSCurrentThreadName.length ? [NSString stringWithFormat:@"Đoạn chat này — %@", gZUSCurrentThreadName] : @"Đoạn chat này";
            perSec[@"rows"] = @[
                @{@"kind": @"lockswitch", @"title": @"Khoá đoạn chat này (Face ID)", @"icon": @"lock"},
                @{@"kind": @"tristate", @"title": @"Ẩn “đã xem” cho đoạn này", @"cat": @1},
                @{@"kind": @"tristate", @"title": @"Ẩn “đang nhập” cho đoạn này", @"cat": @2},
                @{@"kind": @"tristate", @"title": @"Chống thu hồi cho đoạn này", @"cat": @4},
                @{@"kind": @"callblock", @"title": @"Chặn cuộc gọi từ đoạn này"},
                @{@"kind": @"action", @"title": @"Lưu ảnh đại diện / ảnh bìa", @"act": @"saveavatar", @"icon": @"profile"},
                @{@"kind": @"perbool", @"title": @"Khoá gửi đoạn này", @"pkey": @"locksend", @"icon": @"lock"},
                @{@"kind": @"perbool", @"title": @"Làm mờ đoạn này", @"pkey": @"blurchat", @"icon": @"eyeoff"},
            ];
            perSec[@"footer"] = @"Cài riêng thắng cài chung ở tầng màn hình chat. Riêng “đã nhận” chạy ở tầng socket nên luôn theo cài chung.";
        } else {
            perSec[@"header"] = @"Đoạn chat này";
            perSec[@"rows"] = @[@{@"kind": @"info", @"title": @"Mở một đoạn chat rồi mở lại bảng để cài riêng, khoá và xem nhật ký của đoạn đó."}];
        }
        [secs addObject:perSec];
        [secs addObject:@{@"header": @"Chặn theo giờ", @"footer": @"Mặc định TẮT — chỉ khi anh chủ động bật và tự đặt giờ mới có tác dụng. Ngoài khung giờ, các chặn đã-xem / đang-nhập / đã-nhận nằm im; chống thu hồi không bị lịch chi phối.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Bật chặn theo giờ", @"key": ZUS_KEY_SCHED, @"def": @NO, @"icon": @"clock"},
            @{@"kind": @"time", @"title": @"Từ giờ", @"minkey": ZUS_KEY_SCHEDFROM, @"mindef": @(22 * 60), @"icon": @"sunrise"},
            @{@"kind": @"time", @"title": @"Đến giờ", @"minkey": ZUS_KEY_SCHEDTO, @"mindef": @(7 * 60), @"icon": @"sunset"},
        ]}];
        [secs addObject:@{@"header": @"Cuộc gọi", @"footer": @"Chặn cuộc gọi theo từng người nằm trong mục cài riêng của đoạn chat đó (mở đoạn chat rồi mở lại bảng). Xác nhận trước khi gọi: ZUS hỏi lại một lần trước khi Zalo bắt đầu cuộc gọi đi, tránh bấm nhầm.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Xác nhận trước khi gọi", @"key": ZUS_KEY_CONFIRMCALL, @"def": @NO, @"icon": @"phonecheck"},
        ]}];
        [secs addObject:@{@"header": @"Quảng cáo", @"footer": @"Vòng 2: ZUS móc đúng bộ xử lý danh sách chat bên trong Inbox, ô nào bị chỉ mặt là quảng cáo sẽ bị thu chiều cao về 0. Mọi lần chỉ mặt đều ghi vào ZUS.log — nếu giấu nhầm đoạn chat thật, tắt công tắc này là danh sách trở lại bình thường ngay.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Chặn quảng cáo trong danh sách chat", @"key": ZUS_KEY_ADBLOCK, @"def": @NO, @"icon": @"ads"},
        ]}];
        [secs addObject:@{@"header": @"Mở rộng — các khối mới", @"footer": @"Bốn khối gộp thêm ở 1.4.26, tất cả mặc định TẮT — anh chủ động bật từng cái. Viết-lại giữ nguyên bong bóng tin đã thu hồi ngay trong đoạn chat (thử nghiệm — kèm huy hiệu đỏ \"Đã thu hồi\" gắn trên bong bóng). Kho Giọng: gửi file nhạc thành tin thoại. Anonymous: sửa nội dung hiển thị của tin nhắn, chỉ đổi trên máy mình. AI tự trả lời: chỉ trả lời những người trong danh sách cho phép — danh sách trống là không trả lời ai.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Chống thu hồi viết-lại — giữ bong bóng (thử nghiệm)", @"key": ZUS_KEY_REWRITE, @"def": @NO, @"icon": @"recall"},
            @{@"kind": @"switch", @"title": @"Kho Giọng — gửi nhạc thành tin thoại", @"key": ZUS_KEY_VOICEPACK, @"def": @NO, @"icon": @"voicepack"},
            @{@"kind": @"action", @"title": @"Quản lý Kho Giọng", @"act": @"voicepacks", @"icon": @"voicepack"},
            @{@"kind": @"switch", @"title": @"Anonymous — sửa nội dung tin nhắn (máy mình)", @"key": ZUS_KEY_ANON, @"def": @NO, @"icon": @"anonymous"},
            @{@"kind": @"action", @"title": @"Xoá mọi bản sửa Anonymous", @"act": @"anonclear", @"icon": @"anonymous"},
            @{@"kind": @"switch", @"title": @"AI tự trả lời", @"key": ZUS_KEY_AIREPLY, @"def": @NO, @"icon": @"aireply"},
            @{@"kind": @"action", @"title": @"Cấu hình AI tự trả lời", @"act": @"aiconfig", @"icon": @"aireply"},
        ]}];
        [secs addObject:@{@"header": @"Cập nhật Zalo", @"footer": @"Mỗi ngày ZUS tự kiểm tra một lần khi mở Zalo: có bản Zalo mới là hiện thông báo ngay trong Zalo. Bấm Để sau là không nhắc lại bản đó nữa.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Tự kiểm tra cập nhật Zalo", @"key": ZUS_KEY_UPDCHECK, @"def": @YES, @"icon": @"download"},
            @{@"kind": @"action", @"title": @"Kiểm tra cập nhật ngay", @"act": @"updnow", @"icon": @"download"},
        ]}];
        [secs addObject:@{@"header": @"Gửi an toàn & làm mờ", @"footer": @"Cả ba mặc định TẮT, mỗi tính năng một công tắc riêng. Khoá gửi nhầm chỉ áp dụng cho đoạn chat được chỉ định: mở đoạn chat đó, mở lại bảng, gạt trong mục “Đoạn chat này” ở trên. Làm mờ từ 1.4.35 CHỈ áp ở danh sách đoạn chat (tab Tin nhắn) — phần làm mờ trong đoạn chat đã gỡ theo yêu cầu của anh: ấn giữ một dòng ở danh sách để bật/tắt làm mờ dòng đó (mờ liền, ấn giữ lại để bỏ mờ); chỉ định theo đoạn thì gạt trong mục “Đoạn chat này”. Gửi đếm ngược áp dụng cho mọi đoạn chat khi bật.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Khoá gửi nhầm", @"key": ZUS_KEY_SENDLOCK, @"def": @NO, @"icon": @"lock"},
            @{@"kind": @"switch", @"title": @"Làm mờ tin nhắn người chỉ định", @"key": ZUS_KEY_BLUR, @"def": @NO, @"icon": @"eyeoff"},
            @{@"kind": @"switch", @"title": @"Gửi đếm ngược", @"key": ZUS_KEY_COUNTDOWN, @"def": @NO, @"icon": @"clock"},
            @{@"kind": @"action", @"title": [NSString stringWithFormat:@"Thời gian đếm ngược: %d giây (chạm để chọn)", gCDSeconds], @"act": @"cdtime", @"icon": @"clock"},
        ]}];
    } else if (self.zusTab == 2) {
        [secs addObject:@{@"header": @"Danh bạ", @"rows": @[
            @{@"kind": @"action", @"title": @"Sao lưu danh bạ Zalo", @"act": @"backup", @"icon": @"contacts"},
            @{@"kind": @"action", @"title": @"Khôi phục danh bạ (đối chiếu)", @"act": @"restore", @"icon": @"restore"},
            @{@"kind": @"action", @"title": @"Kho tin đã thu hồi", @"act": @"vault", @"icon": @"vault"},
            @{@"kind": @"action", @"title": @"Thay đổi bạn bè", @"act": @"friendchg", @"icon": @"friendchg"},
        ]}];
        [secs addObject:@{@"header": @"Sao lưu tin nhắn & cuộc gọi", @"footer": @"Sao lưu đọc trực tiếp kho dữ liệu của Zalo trên máy (chỉ đọc — không ghi vào kho). Tin nhắn xuất ra .json + .txt dễ đọc; cuộc gọi ra .json + .csv. Backup toàn bộ gộp danh bạ + tin nhắn + cuộc gọi + hồ sơ ZUS vào một thư mục có ngày giờ.", @"rows": @[
            @{@"kind": @"action", @"title": @"Sao lưu tin nhắn", @"act": @"backupmsg", @"icon": @"chat"},
            @{@"kind": @"action", @"title": @"Sao lưu lịch sử cuộc gọi", @"act": @"backupcalls", @"icon": @"callhist"},
            @{@"kind": @"action", @"title": @"Backup toàn bộ dữ liệu", @"act": @"backupall", @"icon": @"backup"},
        ]}];
        [secs addObject:@{@"header": @"Hồ sơ ZUS", @"rows": @[
            @{@"kind": @"action", @"title": @"Xuất hồ sơ ZUS", @"act": @"export", @"icon": @"export"},
            @{@"kind": @"action", @"title": @"Nhập hồ sơ ZUS", @"act": @"import", @"icon": @"import"},
        ]}];
        if (gLockedChats.count) {
            NSMutableArray *rows = [NSMutableArray array];
            for (NSString *tid in gLockedChats)
                [rows addObject:@{@"kind": @"locklist", @"title": [gLockedChats[tid] length] ? gLockedChats[tid] : tid, @"tid": tid}];
            [secs addObject:@{@"header": @"Đoạn chat đã khoá", @"footer": @"Gạt tắt ở đây để mở khoá — lối thoát khi không vào được đoạn chat.", @"rows": rows}];
        }
    } else {
        int preset = ZUSReadInt(ZUS_KEY_THEME, 0);
        NSMutableArray *boRows = [NSMutableArray arrayWithArray:@[
            @{@"kind": @"radio", @"title": @"Tối", @"preset": @0},
            @{@"kind": @"radio", @"title": @"Sáng (trắng, chữ đen)", @"preset": @1},
            @{@"kind": @"radio", @"title": @"Xanh Zalo", @"preset": @2},
            @{@"kind": @"radio", @"title": @"Tự chọn", @"preset": @3},
        ]];
        // 1.4.9: hai nhóm 12 bộ GẬP mặc định (anh chốt) — dòng nhóm
        // hiện bộ đang chọn của nhóm đó; chạm dòng nhóm mới xổ các
        // bộ xuống ngay trong mục.
        NSDictionary *giapSel = (preset >= 4 && preset <= 15) ? ZUSZodiacInfo(preset) : nil;
        [boRows addObject:@{@"kind": @"group", @"group": @"giap",
            @"title": @"12 con giáp",
            @"detail": giapSel ? [NSString stringWithFormat:@"Đang chọn: %@", giapSel[@"name"]] : @"12 bộ • chạm để mở",
            @"iconpreset": giapSel ? @(preset) : @4}];
        if (self.zusGiapOpen) for (int p = 4; p <= 15; p++) {
            NSDictionary *inf = ZUSZodiacInfo(p);
            [boRows addObject:@{@"kind": @"radio", @"title": inf[@"name"], @"preset": @(p)}];
        }
        NSDictionary *cungSel = (preset >= 16 && preset <= 27) ? ZUSZodiacInfo(preset) : nil;
        [boRows addObject:@{@"kind": @"group", @"group": @"cung",
            @"title": @"12 cung hoàng đạo",
            @"detail": cungSel ? [NSString stringWithFormat:@"Đang chọn: %@", cungSel[@"name"]] : @"12 bộ • chạm để mở",
            @"iconpreset": cungSel ? @(preset) : @16}];
        if (self.zusCungOpen) for (int p = 16; p <= 27; p++) {
            NSDictionary *inf = ZUSZodiacInfo(p);
            NSMutableDictionary *r = [NSMutableDictionary dictionaryWithDictionary:@{@"kind": @"radio", @"title": inf[@"name"], @"preset": @(p)}];
            if (inf[@"sub"]) r[@"detail"] = inf[@"sub"];
            [boRows addObject:r];
        }
        [secs addObject:@{@"header": @"Bộ màu", @"rows": boRows, @"mark": @(preset)}];
        NSDictionary *t = ZUSTheme();
        [secs addObject:@{@"header": @"Tự chọn từng phần", @"footer": @"Chạm một phần để chọn màu — bảng tự chuyển sang bộ Tự chọn.", @"rows": @[
            @{@"kind": @"color", @"title": @"Nền", @"colkey": ZUS_KEY_COLBG, @"color": t[@"bg"]},
            @{@"kind": @"color", @"title": @"Thanh tab & tiêu đề", @"colkey": ZUS_KEY_COLBAR, @"color": t[@"bar"]},
            @{@"kind": @"color", @"title": @"Chữ", @"colkey": ZUS_KEY_COLTEXT, @"color": t[@"text"]},
            @{@"kind": @"color", @"title": @"Công tắc & nút", @"colkey": ZUS_KEY_COLACCENT, @"color": t[@"accent"]},
        ]}];
        [secs addObject:@{@"header": @"Tab của Zalo", @"footer": @"Mặc định KHÔNG ẩn tab nào — mỗi tab chỉ ẩn khi anh tự bật công tắc của nó. Đổi công tắc xong đóng bảng là Zalo áp dụng ngay.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Ẩn tab Khám phá", @"key": ZUS_KEY_HIDETABDISC, @"def": @NO, @"icon": @"tabhide"},
            @{@"kind": @"switch", @"title": @"Ẩn tab Tường nhà", @"key": ZUS_KEY_HIDETABTIME, @"def": @NO, @"icon": @"tabhide"},
        ]}];
        [secs addObject:@{@"header": @"Trong Zalo", @"rows": @[
            @{@"kind": @"switch", @"title": @"Nút mở bảng trong màn hình chat", @"key": ZUS_KEY_INAPP, @"def": @YES, @"icon": @"eyechat"},
            @{@"kind": @"action", @"title": @"Đặt lại vị trí nút mắt", @"act": @"eyeReset", @"icon": @"eyechat"},
            @{@"kind": @"switch", @"title": @"Ấn giữ thanh tab mở bảng ZUS", @"key": ZUS_KEY_LONGTAB, @"def": @YES, @"icon": @"tab0"},
            @{@"kind": @"switch", @"title": @"Giữ màn hình sáng khi dùng Zalo", @"key": ZUS_KEY_AWAKE, @"def": @NO, @"icon": @"awake"},
            @{@"kind": @"switch", @"title": @"Che nội dung khi thoát ra đa nhiệm", @"key": ZUS_KEY_SHIELD, @"def": @NO, @"icon": @"eyeoff"},
        ]}];
        [secs addObject:@{@"header": @"Khác", @"footer": @"Cảnh báo link đang ở mức dò: quét link trong tin nhắn, gặp link rút gọn hoặc tên miền nhái ngân hàng / ví / Zalo thì bật cảnh báo. Mọi link gặp được đều ghi vào ZUS.log để hiệu chỉnh.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Tải Story về máy", @"key": ZUS_KEY_STORYDL, @"def": @NO},
            @{@"kind": @"switch", @"title": @"Cảnh báo link đáng ngờ", @"key": ZUS_KEY_LINKWARN, @"def": @NO, @"icon": @"link"},
            @{@"kind": @"switch", @"title": @"Gửi ảnh chất lượng gốc (thử nghiệm)", @"key": ZUS_KEY_PHOTOORIG, @"def": @NO},
            @{@"kind": @"switch", @"title": @"Thêm emoji react (thử nghiệm)", @"key": ZUS_KEY_MOREEMOJI, @"def": @NO},
        ]}];
        [secs addObject:@{@"header": @"Bản quyền", @"footer": @"Bản dùng thật: chưa nhập key hợp lệ thì mọi chức năng ZUS đều tắt — kể cả trang ZUS trong Cài đặt. Kích hoạt một lần, dùng theo thời hạn của key.", @"rows": @[
            @{@"kind": @"info2", @"title": @"Trạng thái", @"detail": ZUSLicenseStatusText(), @"icon": @"info"},
            @{@"kind": @"action", @"title": @"Mã máy — chạm để chép", @"act": @"copycode", @"icon": @"flask"},
            @{@"kind": @"action", @"title": @"Nhập key kích hoạt", @"act": @"activate", @"icon": @"key"},
        ]}];
        [secs addObject:@{@"header": @"Trạng thái", @"rows": @[
            @{@"kind": @"action", @"title": @"Xem trạng thái dò", @"act": @"diag", @"icon": @"activity"},
            @{@"kind": @"action", @"title": @"Xem nhật ký", @"act": @"logview", @"icon": @"log"},
            @{@"kind": @"action", @"title": @"Báo cáo lỗi (.ips)", @"act": @"crashlist", @"icon": @"warn"},
        ]}];
        [secs addObject:@{@"header": @"", @"footer": @"ZUS 1.4.61 • Thay đổi ăn ngay, không cần mở lại Zalo.", @"rows": @[
            @{@"kind": @"switch", @"title": @"Ghi log gỡ lỗi", @"key": ZUS_KEY_DEBUG, @"def": @YES},
        ]}];
    }
    self.zusSecs = secs;
    [self zu_updateTabHeader];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return (NSInteger)self.zusSecs.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)[self.zusSecs[(NSUInteger)section][@"rows"] count];
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *h = self.zusSecs[(NSUInteger)section][@"header"];
    return h.length ? h : nil;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    @try {
        NSString *kind = [self zu_rowAt:indexPath][@"kind"];
        if ([kind isEqualToString:@"hero"]) return 236;
        if ([kind isEqualToString:@"stats"]) return 112;
        if ([kind isEqualToString:@"journal"]) return 66;
    } @catch (NSException *ex) {
        static int sHLog = 0;
        if (sHLog < 5) { sHLog++; ZUSLog(@"bảng ZUS: NGOẠI LỆ ở heightForRow: %@ — %@", ex.name, ex.reason); }
    }
    return UITableViewAutomaticDimension;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return self.zusSecs[(NSUInteger)section][@"footer"];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *row = [self zu_rowAt:indexPath];
    NSString *kind = row[@"kind"];
    { static int sCellLog = 0;
      if (sCellLog < 3) { sCellLog++; ZUSLog(@"bảng ZUS: dựng ô %d kind=%@", sCellLog, kind); } }
    NSDictionary *t = self.zusTheme;
    UITableViewCellStyle style = ([kind isEqualToString:@"info2"] || [kind isEqualToString:@"time"] || [kind isEqualToString:@"group"] || ([kind isEqualToString:@"radio"] && row[@"detail"])) ? UITableViewCellStyleSubtitle : UITableViewCellStyleDefault;
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:style reuseIdentifier:nil];
    cell.backgroundColor = t[@"surface"];
    cell.textLabel.text = row[@"title"];
    cell.textLabel.textColor = t[@"text"];
    cell.textLabel.numberOfLines = 0;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    if ([kind isEqualToString:@"hero"]) {
        @try {
        cell.backgroundColor = [UIColor clearColor];
        UIStackView *st = [[UIStackView alloc] initWithFrame:CGRectZero];
        st.axis = UILayoutConstraintAxisVertical;
        st.alignment = UIStackViewAlignmentCenter;
        st.spacing = 10;
        st.translatesAutoresizingMaskIntoConstraints = NO;
        [cell.contentView addSubview:st];
        // 1.4.0: orb cắt giữa (chữ ZUS phủ đầy vòng) + quầng sáng accent
        // phía sau — đĩa sáng nằm ở view đệm KHÔNG cắt (orb tự cắt tròn
        // nên bóng phải đặt ở view cha mới tỏa ra ngoài được). Mọi
        // addSubview đều đứng trước activateConstraints (bài học 1.3.8).
        UIView *orbBox = [[UIView alloc] initWithFrame:CGRectZero];
        orbBox.translatesAutoresizingMaskIntoConstraints = NO;
        UIView *halo = [[UIView alloc] initWithFrame:CGRectZero];
        halo.backgroundColor = [t[@"accent"] colorWithAlphaComponent:0.30];
        halo.layer.cornerRadius = 59;
        halo.layer.shadowColor = ((UIColor *)t[@"accent"]).CGColor;
        halo.layer.shadowRadius = 18;
        halo.layer.shadowOpacity = ([t[@"preset"] intValue] == 0) ? 0.55 : 0.0;
        halo.layer.shadowOffset = CGSizeZero;
        halo.translatesAutoresizingMaskIntoConstraints = NO;
        [orbBox addSubview:halo];
        UIImageView *orb = [[UIImageView alloc] initWithImage:ZUSOrbHeroImage()];
        orb.contentMode = UIViewContentModeScaleAspectFill;
        orb.clipsToBounds = YES;
        orb.layer.cornerRadius = 59;
        orb.layer.borderWidth = 1.5;
        orb.layer.borderColor = [t[@"accent"] colorWithAlphaComponent:0.65].CGColor;
        orb.translatesAutoresizingMaskIntoConstraints = NO;
        [orbBox addSubview:orb];
        [st addArrangedSubview:orbBox];
        UILabel *tag = [[UILabel alloc] initWithFrame:CGRectZero];
        tag.text = @"Đọc tin nhắn không để lại dấu vết";
        tag.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
        tag.textColor = t[@"text"];
        tag.textAlignment = NSTextAlignmentCenter;
        [st addArrangedSubview:tag];
        UIView *pill = [[UIView alloc] initWithFrame:CGRectZero];
        pill.backgroundColor = [t[@"accent"] colorWithAlphaComponent:0.22];
        pill.layer.cornerRadius = 13;
        pill.layer.borderWidth = 1;
        pill.layer.borderColor = [t[@"accent"] colorWithAlphaComponent:0.55].CGColor;
        pill.translatesAutoresizingMaskIntoConstraints = NO;
        UILabel *pl = [[UILabel alloc] initWithFrame:CGRectZero];
        pl.text = gLicensed ? [NSString stringWithFormat:@"ĐÃ KÍCH HOẠT — %@", gLicenseName] : @"CHƯA KÍCH HOẠT";
        pl.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
        pl.textColor = t[@"text"];
        pl.translatesAutoresizingMaskIntoConstraints = NO;
        [pill addSubview:pl];
        [st addArrangedSubview:pill];
        [NSLayoutConstraint activateConstraints:@[
            [st.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:14],
            [st.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-14],
            [st.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
            [st.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
            [orbBox.widthAnchor constraintEqualToConstant:118],
            [orbBox.heightAnchor constraintEqualToConstant:118],
            [halo.topAnchor constraintEqualToAnchor:orbBox.topAnchor],
            [halo.bottomAnchor constraintEqualToAnchor:orbBox.bottomAnchor],
            [halo.leadingAnchor constraintEqualToAnchor:orbBox.leadingAnchor],
            [halo.trailingAnchor constraintEqualToAnchor:orbBox.trailingAnchor],
            [orb.topAnchor constraintEqualToAnchor:orbBox.topAnchor],
            [orb.bottomAnchor constraintEqualToAnchor:orbBox.bottomAnchor],
            [orb.leadingAnchor constraintEqualToAnchor:orbBox.leadingAnchor],
            [orb.trailingAnchor constraintEqualToAnchor:orbBox.trailingAnchor],
            [pl.topAnchor constraintEqualToAnchor:pill.topAnchor constant:6],
            [pl.bottomAnchor constraintEqualToAnchor:pill.bottomAnchor constant:-6],
            [pl.leadingAnchor constraintEqualToAnchor:pill.leadingAnchor constant:14],
            [pl.trailingAnchor constraintEqualToAnchor:pill.trailingAnchor constant:-14],
        ]];
        return cell;
        } @catch (NSException *ex) {
            ZUSLog(@"bảng ZUS: NGOẠI LỆ dựng ô hero: %@ — %@", ex.name, ex.reason);
        }
    }
    if ([kind isEqualToString:@"stats"]) {
        @try {
        NSArray *cols = @[
            @[@"eye", @"Đã xem", @(gBlockedRead)],
            @[@"typing", @"Đang nhập", @(gBlockedTyping)],
            @[@"delivered", @"Đã nhận", @(gBlockedDelivered)],
            @[@"recall", @"Thu hồi", @(gBlockedRecall)],
        ];
        UIStackView *st = [[UIStackView alloc] initWithFrame:CGRectZero];
        st.axis = UILayoutConstraintAxisHorizontal;
        st.distribution = UIStackViewDistributionFillEqually;
        st.spacing = 8;
        st.translatesAutoresizingMaskIntoConstraints = NO;
        [cell.contentView addSubview:st];
        for (NSArray *c in cols) {
            UIStackView *col = [[UIStackView alloc] initWithFrame:CGRectZero];
            col.axis = UILayoutConstraintAxisVertical;
            col.alignment = UIStackViewAlignmentCenter;
            col.spacing = 4;
            UIImageView *iv = [[UIImageView alloc] initWithImage:ZUSAssetImage(c[0])];
            iv.contentMode = UIViewContentModeScaleAspectFit;
            // 1.4.0: icon thống kê phát sáng MẠNH ở bộ Cinematic
            iv.layer.shadowColor = ((UIColor *)t[@"accent"]).CGColor;
            iv.layer.shadowRadius = 8;
            iv.layer.shadowOpacity = ([t[@"preset"] intValue] == 0) ? 0.95 : 0.0;
            iv.layer.shadowOffset = CGSizeZero;
            iv.translatesAutoresizingMaskIntoConstraints = NO;
            UILabel *cap = [[UILabel alloc] initWithFrame:CGRectZero];
            cap.text = c[1];
            cap.font = [UIFont systemFontOfSize:11];
            cap.textColor = [t[@"text"] colorWithAlphaComponent:0.6];
            UILabel *num = [[UILabel alloc] initWithFrame:CGRectZero];
            num.text = [c[2] stringValue];
            num.font = [UIFont systemFontOfSize:21 weight:UIFontWeightBold];
            num.textColor = t[@"text"];
            [col addArrangedSubview:iv];
            [col addArrangedSubview:cap];
            [col addArrangedSubview:num];
            [st addArrangedSubview:col];
            [NSLayoutConstraint activateConstraints:@[
                [iv.widthAnchor constraintEqualToConstant:26],
                [iv.heightAnchor constraintEqualToConstant:26],
            ]];
        }
        [NSLayoutConstraint activateConstraints:@[
            [st.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:12],
            [st.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-12],
            [st.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
            [st.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        ]];
        return cell;
        } @catch (NSException *ex) {
            ZUSLog(@"bảng ZUS: NGOẠI LỆ dựng ô stats: %@ — %@", ex.name, ex.reason);
        }
    }
    if ([kind isEqualToString:@"journal"]) {
        @try {
        cell.textLabel.text = nil;
        NSString *ttl = row[@"title"];
        UIStackView *st = [[UIStackView alloc] initWithFrame:CGRectZero];
        st.axis = UILayoutConstraintAxisHorizontal;
        st.alignment = UIStackViewAlignmentCenter;
        st.spacing = 12;
        st.translatesAutoresizingMaskIntoConstraints = NO;
        [cell.contentView addSubview:st];
        UIView *av = [[UIView alloc] initWithFrame:CGRectZero];
        av.backgroundColor = [t[@"accent"] colorWithAlphaComponent:0.30];
        av.layer.cornerRadius = 22;
        av.translatesAutoresizingMaskIntoConstraints = NO;
        UILabel *ini = [[UILabel alloc] initWithFrame:CGRectZero];
        ini.text = ttl.length ? [[ttl substringToIndex:1] uppercaseString] : @"?";
        ini.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
        ini.textColor = [UIColor whiteColor];
        ini.textAlignment = NSTextAlignmentCenter;
        ini.translatesAutoresizingMaskIntoConstraints = NO;
        [av addSubview:ini];
        [st addArrangedSubview:av];
        UIStackView *vs = [[UIStackView alloc] initWithFrame:CGRectZero];
        vs.axis = UILayoutConstraintAxisVertical;
        vs.spacing = 2;
        UILabel *nl = [[UILabel alloc] initWithFrame:CGRectZero];
        nl.text = ttl;
        nl.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
        nl.textColor = t[@"text"];
        UILabel *dl = [[UILabel alloc] initWithFrame:CGRectZero];
        dl.text = row[@"detail"];
        dl.font = [UIFont systemFontOfSize:12];
        dl.textColor = [t[@"text"] colorWithAlphaComponent:0.6];
        dl.numberOfLines = 2;
        [vs addArrangedSubview:nl];
        [vs addArrangedSubview:dl];
        [st addArrangedSubview:vs];
        UIView *pill = [[UIView alloc] initWithFrame:CGRectZero];
        pill.backgroundColor = [t[@"accent"] colorWithAlphaComponent:0.22];
        pill.layer.cornerRadius = 12;
        pill.translatesAutoresizingMaskIntoConstraints = NO;
        UILabel *bl = [[UILabel alloc] initWithFrame:CGRectZero];
        bl.text = [row[@"total"] stringValue] ?: @"0";
        bl.font = [UIFont systemFontOfSize:14 weight:UIFontWeightBold];
        bl.textColor = t[@"text"];
        bl.translatesAutoresizingMaskIntoConstraints = NO;
        [pill addSubview:bl];
        [st addArrangedSubview:pill];
        [NSLayoutConstraint activateConstraints:@[
            [st.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:9],
            [st.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-9],
            [st.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
            [st.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
            [av.widthAnchor constraintEqualToConstant:44],
            [av.heightAnchor constraintEqualToConstant:44],
            [ini.topAnchor constraintEqualToAnchor:av.topAnchor],
            [ini.bottomAnchor constraintEqualToAnchor:av.bottomAnchor],
            [ini.leadingAnchor constraintEqualToAnchor:av.leadingAnchor],
            [ini.trailingAnchor constraintEqualToAnchor:av.trailingAnchor],
            [bl.topAnchor constraintEqualToAnchor:pill.topAnchor constant:5],
            [bl.bottomAnchor constraintEqualToAnchor:pill.bottomAnchor constant:-5],
            [bl.leadingAnchor constraintEqualToAnchor:pill.leadingAnchor constant:11],
            [bl.trailingAnchor constraintEqualToAnchor:pill.trailingAnchor constant:-11],
        ]];
        return cell;
        } @catch (NSException *ex) {
            ZUSLog(@"bảng ZUS: NGOẠI LỆ dựng ô journal: %@ — %@", ex.name, ex.reason);
        }
    }
    if (row[@"icon"]) {
        UIImage *im = ZUSAssetImage(row[@"icon"]);
        if (im) cell.imageView.image = im;
        // 1.4.0: icon neon phát sáng MẠNH ở bộ màu Cinematic (ô tái dùng
        // phải tắt bóng khi không thuộc bộ màu này).
        if (im && [self.zusTheme[@"preset"] intValue] == 0) {
            cell.imageView.layer.shadowColor = ((UIColor *)self.zusTheme[@"accent"]).CGColor;
            cell.imageView.layer.shadowRadius = 8;
            cell.imageView.layer.shadowOpacity = 0.95;
            cell.imageView.layer.shadowOffset = CGSizeZero;
        } else {
            cell.imageView.layer.shadowOpacity = 0;
        }
    } else {
        cell.imageView.layer.shadowOpacity = 0;
    }
    if ([kind isEqualToString:@"perbool"]) {
        // 1.4.29: công tắc bật/tắt theo đoạn chat đang mở (khoá
        // gửi đoạn này / làm mờ đoạn này) — trạng thái đọc từ
        // kho perChat, ghi qua zu_switchChanged: như tristate.
        UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectZero];
        sw.onTintColor = t[@"accent"];
        sw.tag = (indexPath.section << 8) | indexPath.row;
        id pv = gPerChat[gZUSCurrentThreadID][row[@"pkey"]];
        sw.on = [pv isKindOfClass:[NSNumber class]] ? [pv boolValue] : NO;
        [sw addTarget:self action:@selector(zu_switchChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    }
    if ([kind isEqualToString:@"switch"] || [kind isEqualToString:@"lockswitch"] || [kind isEqualToString:@"locklist"]) {
        UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectZero];
        sw.onTintColor = t[@"accent"];
        sw.tag = (indexPath.section << 8) | indexPath.row;
        if ([kind isEqualToString:@"switch"]) sw.on = ZUSReadBool(row[@"key"], [row[@"def"] boolValue]);
        else if ([kind isEqualToString:@"lockswitch"]) sw.on = gLockedChats[gZUSCurrentThreadID] != nil;
        else sw.on = YES;
        [sw addTarget:self action:@selector(zu_switchChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = sw;
    } else if ([kind isEqualToString:@"tristate"]) {
        UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Chung", @"Bật", @"Tắt"]];
        seg.frame = CGRectMake(0, 0, 170, 30);
        seg.tag = (indexPath.section << 8) | indexPath.row;
        id v = gPerChat[gZUSCurrentThreadID][ZUSCatKey([row[@"cat"] intValue])];
        seg.selectedSegmentIndex = [v isKindOfClass:[NSNumber class]] ? ([v intValue] == 1 ? 1 : 2) : 0;
        // 1.1.8: nhuộm trạng thái chọn của nút phân đoạn — bản cũ để mặc
        // định hệ thống (xám trắng) nên nút đang chọn chìm hẳn, không
        // phân biệt được chọn/chưa (anh phản ánh từ ảnh chụp 1.1.7).
        seg.selectedSegmentTintColor = t[@"accent"];
        seg.backgroundColor = [t[@"text"] colorWithAlphaComponent:0.08];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor], NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold]} forState:UIControlStateSelected];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: t[@"text"]} forState:UIControlStateNormal];
        [seg addTarget:self action:@selector(zu_triChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = seg;
    } else if ([kind isEqualToString:@"callblock"]) {
        UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"Tắt", @"Im lặng", @"Máy bận"]];
        seg.frame = CGRectMake(0, 0, 200, 30);
        seg.tag = (indexPath.section << 8) | indexPath.row;
        id v = gCallBlock[gZUSCurrentThreadID];
        seg.selectedSegmentIndex = [v isKindOfClass:[NSNumber class]] ? [v intValue] : 0;
        seg.selectedSegmentTintColor = t[@"accent"];
        seg.backgroundColor = [t[@"text"] colorWithAlphaComponent:0.08];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor whiteColor], NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold]} forState:UIControlStateSelected];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: t[@"text"]} forState:UIControlStateNormal];
        [seg addTarget:self action:@selector(zu_callBlockChanged:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = seg;
    } else if ([kind isEqualToString:@"time"]) {
        cell.detailTextLabel.text = ZUSMinToStr(ZUSReadInt(row[@"minkey"], [row[@"mindef"] intValue]));
        cell.detailTextLabel.textColor = [t[@"text"] colorWithAlphaComponent:0.6];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    } else if ([kind isEqualToString:@"radio"]) {
        // 1.3.9: chấm màu theo đúng màu nhấn của từng bộ màu.
        int pv = [row[@"preset"] intValue];
        if (pv >= 4) {
            // 1.4.9: 24 bộ con giáp/cung hoàng đạo — mỗi bộ một biểu
            // tượng riêng, không bộ nào trùng bộ nào.
            cell.imageView.image = ZUSZodiacIcon(pv);
        } else {
            UIColor *swc = pv == 0 ? [UIColor colorWithRed:0.38 green:0.56 blue:1.0 alpha:1.0]
                         : pv == 1 ? [UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0]
                         : pv == 2 ? [UIColor colorWithRed:0.0 green:0.41 blue:1.0 alpha:1.0]
                         : ZUSColorFromHex(ZUSReadString(ZUS_KEY_COLACCENT), [UIColor systemBlueColor]);
            cell.imageView.image = ZUSSwatchImage(swc);
        }
        cell.detailTextLabel.text = row[@"detail"];
        cell.detailTextLabel.textColor = [t[@"text"] colorWithAlphaComponent:0.6];
        int cur = [self.zusSecs[(NSUInteger)indexPath.section][@"mark"] intValue];
        cell.accessoryType = ([row[@"preset"] intValue] == cur) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    } else if ([kind isEqualToString:@"group"]) {
        // 1.4.9: dòng nhóm xổ/xuống — icon của bộ đang chọn trong
        // nhóm (chưa chọn thì lấy bộ đầu nhóm), dòng phụ hiện bộ
        // đang chọn, mũi tên › khi đang gập / ⌄ khi đang mở.
        cell.imageView.image = ZUSZodiacIcon([row[@"iconpreset"] intValue]);
        cell.detailTextLabel.text = row[@"detail"];
        cell.detailTextLabel.textColor = [t[@"text"] colorWithAlphaComponent:0.6];
        BOOL open = [row[@"group"] isEqualToString:@"giap"] ? self.zusGiapOpen : self.zusCungOpen;
        UILabel *chev = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 24, 24)];
        chev.text = open ? @"⌄" : @"›";
        chev.font = [UIFont systemFontOfSize:22 weight:UIFontWeightSemibold];
        chev.textColor = [t[@"text"] colorWithAlphaComponent:0.4];
        chev.textAlignment = NSTextAlignmentCenter;
        cell.accessoryView = chev;
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    } else if ([kind isEqualToString:@"color"]) {
        UIView *swatch = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 26, 26)];
        swatch.backgroundColor = row[@"color"];
        swatch.layer.cornerRadius = 13;
        swatch.layer.borderWidth = 1;
        swatch.layer.borderColor = [t[@"text"] colorWithAlphaComponent:0.3].CGColor;
        cell.accessoryView = swatch;
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    } else if ([kind isEqualToString:@"action"]) {
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    } else if ([kind isEqualToString:@"info"]) {
        cell.textLabel.textColor = [t[@"text"] colorWithAlphaComponent:0.55];
        cell.textLabel.font = [UIFont systemFontOfSize:14];
    } else if ([kind isEqualToString:@"info2"]) {
        cell.detailTextLabel.text = row[@"detail"];
        cell.detailTextLabel.textColor = [t[@"text"] colorWithAlphaComponent:0.6];
    }
    return cell;
}

- (void)zu_switchChanged:(UISwitch *)sender {
    NSIndexPath *ip = [NSIndexPath indexPathForRow:(sender.tag & 0xFF) inSection:(sender.tag >> 8)];
    NSDictionary *row = [self zu_rowAt:ip];
    NSString *kind = row[@"kind"];
    if ([kind isEqualToString:@"perbool"]) {
        // 1.4.29: cài riêng dạng bật/tắt theo đoạn chat (khoá
        // gửi / làm mờ đoạn này) — ghi vào đúng kho perChat
        // như nhánh tristate: bật thì ghi @YES, tắt thì xoá.
        NSMutableDictionary *per = [gPerChat mutableCopy] ?: [NSMutableDictionary dictionary];
        NSMutableDictionary *entry = [per[gZUSCurrentThreadID] mutableCopy] ?: [NSMutableDictionary dictionary];
        if (sender.on) entry[row[@"pkey"]] = @YES;
        else [entry removeObjectForKey:row[@"pkey"]];
        if (entry.count) per[gZUSCurrentThreadID] = entry;
        else [per removeObjectForKey:gZUSCurrentThreadID];
        ZUSWriteSharedValue(ZUS_KEY_PERCHAT, per);
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
        ZUSLoadPrefs();
        // 1.4.48: vừa ghi chỉ định mờ (bật hay
        // tắt) là hẹn áp lại ngay trên các ô
        // danh sách đang hiện — bản cũ chỉ ghi
        // vào kho, phải chờ ô xếp lại bố cục
        // mới thấy nên anh thấy "chưa ăn liền".
        if ([row[@"pkey"] isEqualToString:@"blurchat"]) ZUSListScheduleVisibleReapply();
        if ([row[@"pkey"] isEqualToString:@"blurchat"] && sender.on)
            ZUSLog(@"làm mờ: đã chỉ định đoạn %@ — uid người kia sẽ được ghi nhận khi tin đến của họ hiện trong đoạn", gZUSCurrentThreadID);
        if ([row[@"pkey"] isEqualToString:@"locksend"])
            ZUSLog(@"khoá gửi: đoạn %@ — %@", gZUSCurrentThreadID, sender.on ? @"đã chỉ định KHOÁ gửi" : @"đã bỏ chỉ định khoá gửi");
        return;
    }
    if ([kind isEqualToString:@"switch"]) {
        ZUSSetPrefBool(row[@"key"], sender.on);
        if ([row[@"key"] isEqualToString:ZUS_KEY_INAPP] && !sender.on) [self zu_rebuild];
    } else if ([kind isEqualToString:@"lockswitch"]) {
        NSMutableDictionary *locked = [gLockedChats mutableCopy] ?: [NSMutableDictionary dictionary];
        if (sender.on) locked[gZUSCurrentThreadID] = gZUSCurrentThreadName ?: @"";
        else [locked removeObjectForKey:gZUSCurrentThreadID];
        ZUSWriteSharedValue(ZUS_KEY_LOCKED, locked);
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
        ZUSLog(@"khoá đoạn chat: %@ đoạn %@", sender.on ? @"ĐÃ KHOÁ" : @"đã mở khoá", gZUSCurrentThreadID);
        [self zu_refresh];
    } else if ([kind isEqualToString:@"locklist"]) {
        if (!sender.on) {
            NSMutableDictionary *locked = [gLockedChats mutableCopy] ?: [NSMutableDictionary dictionary];
            [locked removeObjectForKey:row[@"tid"]];
            ZUSWriteSharedValue(ZUS_KEY_LOCKED, locked);
            CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
            [self zu_refresh];
        }
    }
}

- (void)zu_triChanged:(UISegmentedControl *)sender {
    NSIndexPath *ip = [NSIndexPath indexPathForRow:(sender.tag & 0xFF) inSection:(sender.tag >> 8)];
    NSDictionary *row = [self zu_rowAt:ip];
    NSString *catKey = ZUSCatKey([row[@"cat"] intValue]);
    NSMutableDictionary *per = [gPerChat mutableCopy] ?: [NSMutableDictionary dictionary];
    NSMutableDictionary *entry = [per[gZUSCurrentThreadID] mutableCopy] ?: [NSMutableDictionary dictionary];
    if (sender.selectedSegmentIndex == 0) [entry removeObjectForKey:catKey];
    else entry[catKey] = @(sender.selectedSegmentIndex == 1 ? 1 : 0);
    if (entry.count) per[gZUSCurrentThreadID] = entry;
    else [per removeObjectForKey:gZUSCurrentThreadID];
    ZUSWriteSharedValue(ZUS_KEY_PERCHAT, per);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
    ZUSLoadPrefs();
}

- (void)zu_callBlockChanged:(UISegmentedControl *)sender {
    NSMutableDictionary *cb = [gCallBlock mutableCopy] ?: [NSMutableDictionary dictionary];
    if (sender.selectedSegmentIndex == 0) [cb removeObjectForKey:gZUSCurrentThreadID];
    else cb[gZUSCurrentThreadID] = @(sender.selectedSegmentIndex);
    ZUSWriteSharedValue(ZUS_KEY_CALLBLOCK, cb);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
    ZUSLoadPrefs();
    ZUSLog(@"chặn cuộc gọi: đoạn %@ -> %@", gZUSCurrentThreadID,
           sender.selectedSegmentIndex == 1 ? @"IM LẶNG" : (sender.selectedSegmentIndex == 2 ? @"MÁY BẬN" : @"tắt"));
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary *row = [self zu_rowAt:indexPath];
    NSString *kind = row[@"kind"];
    if ([kind isEqualToString:@"action"]) {
        NSString *act = row[@"act"];
        if ([act isEqualToString:@"backup"]) [self zus_backupContacts];
        else if ([act isEqualToString:@"backupmsg"]) [self zus_backupMessages];
        else if ([act isEqualToString:@"backupcalls"]) [self zus_backupCalls];
        else if ([act isEqualToString:@"backupall"]) [self zus_backupAll];
        else if ([act isEqualToString:@"friendchg"]) [self zus_showFriendChanges];
        else if ([act isEqualToString:@"saveavatar"]) [self zus_saveAvatarCover];
        else if ([act isEqualToString:@"restore"]) [self zus_restoreContacts];
        else if ([act isEqualToString:@"export"]) [self zus_exportProfile];
        else if ([act isEqualToString:@"import"]) [self zus_importProfile];
        else if ([act isEqualToString:@"diag"]) [self zu_showDiag];
        else if ([act isEqualToString:@"logview"]) [self zu_showLog];
        else if ([act isEqualToString:@"crashlist"]) [self zu_showCrashReports];
        else if ([act isEqualToString:@"vault"]) [self zus_showVault];
        else if ([act isEqualToString:@"copycode"]) {
            [UIPasteboard generalPasteboard].string = ZUSDeviceCode();
            [self zus_showMessage:[NSString stringWithFormat:@"Đã chép mã máy: %@", ZUSDeviceCode()]];
        }
        else if ([act isEqualToString:@"activate"]) ZUSShowActivationPopup();
        else if ([act isEqualToString:@"eyeReset"]) [self zu_resetEyePosition];
        else if ([act isEqualToString:@"voicepacks"]) {
            if (ZUSModEnabled(ZUSModFeatureVoice)) ZUSVoiceOpenManager(self);
            else [self zus_showMessage:@"Kho Giọng đang tắt — anh bật công tắc Kho Giọng ở mục Mở rộng trước nhé."];
        }
        else if ([act isEqualToString:@"anonclear"]) {
            ZUSAnonClearAll();
            [self zus_showMessage:@"Đã xoá toàn bộ bản sửa Anonymous — nội dung các tin nhắn trở lại như gốc."];
        }
        else if ([act isEqualToString:@"cdtime"]) {
            // 1.4.31 F3a: chọn thời gian bằng bảng chọn dạng
            // action sheet (bản cũ chạm-để-đổi vòng tròn
            // 5→10→15→30→60 — anh phản ánh không có bảng
            // option để chọn đúng số mình muốn).
            int cur = ZUSReadInt(ZUS_KEY_CDSECONDS, 10);
            UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Thời gian đếm ngược gửi" message:@"Chọn số giây giữ tin trước khi gửi thật. Chạm nút gửi lần nữa trong lúc đếm để huỷ và lấy lại chữ." preferredStyle:UIAlertControllerStyleActionSheet];
            __weak typeof(self) wself = self;
            for (NSNumber *opt in @[@5, @10, @15, @30, @60]) {
                int v = opt.intValue;
                NSString *t = [NSString stringWithFormat:@"%d giây%@", v, v == cur ? @" ✓" : @""];
                [sheet addAction:[UIAlertAction actionWithTitle:t style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) {
                    ZUSWriteSharedValue(ZUS_KEY_CDSECONDS, @(v));
                    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
                    ZUSLoadPrefs();
                    [wself zus_showMessage:[NSString stringWithFormat:@"Đã đặt thời gian đếm ngược gửi: %d giây.\n\nCách dùng: mở đoạn chat, gõ tin rồi chạm nút gửi như thường — tin bị giữ lại, nút gửi hiện số giây đếm ngược; chạm nút lần nữa trong lúc đếm để huỷ và lấy lại chữ; hết giờ tin mới gửi thật.", v]];
                    [wself zu_rebuild];
                    [wself.zusTV reloadData];
                }]];
            }
            [sheet addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
            if (sheet.popoverPresentationController) {
                sheet.popoverPresentationController.sourceView = self.view;
                sheet.popoverPresentationController.sourceRect = CGRectMake(self.view.bounds.size.width / 2, self.view.bounds.size.height / 2, 1, 1);
                sheet.popoverPresentationController.permittedArrowDirections = 0;
            }
            [self presentViewController:sheet animated:YES completion:nil];
        }
        else if ([act isEqualToString:@"updnow"]) {
            if (!gUpdCheck) {
                [self zus_showMessage:@"Công tắc 'Tự kiểm tra cập nhật Zalo' đang tắt — anh bật công tắc đó rồi kiểm tra nhé."];
            } else {
                ZUSUpdateCheck(YES);
                [self zus_showMessage:@"Đang kiểm tra… có bản mới sẽ hiện thông báo."];
            }
        }
        else if ([act isEqualToString:@"aiconfig"]) ZUSAIRPresentConfig(self);
    } else if ([kind isEqualToString:@"time"]) {
        ZUSTimePickerController *tp = [[ZUSTimePickerController alloc] init];
        tp.title = row[@"title"];
        tp.zusInitial = ZUSReadInt(row[@"minkey"], [row[@"mindef"] intValue]);
        NSString *mk = row[@"minkey"];
        tp.zusDone = ^(int minutes) {
            ZUSWriteSharedValue(mk, @(minutes));
            CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
            ZUSLoadPrefs();
            [self zu_refresh];
        };
        [self.navigationController pushViewController:tp animated:YES];
    } else if ([kind isEqualToString:@"group"]) {
        // 1.4.9: chạm dòng nhóm = xổ xuống / gập lại tại chỗ, không
        // đổi bộ màu đang dùng.
        BOOL open;
        if ([row[@"group"] isEqualToString:@"giap"]) { self.zusGiapOpen = !self.zusGiapOpen; open = self.zusGiapOpen; }
        else { self.zusCungOpen = !self.zusCungOpen; open = self.zusCungOpen; }
        ZUSLog(@"theme: anh chạm dòng nhóm '%@' — nay %@ nhóm", row[@"title"], open ? @"XỔ" : @"GẬP");
        [self zu_rebuild];
        [self.zusTV reloadData];
    } else if ([kind isEqualToString:@"radio"]) {
        // 1.4.8: lần đầu vào bộ Tự chọn mà chưa từng lưu màu riêng thì
        // gieo cả 4 phần bằng màu bộ đang xem — vào Tự chọn không làm
        // bảng nhảy màu.
        if ([row[@"preset"] intValue] == 3 && !ZUSReadObject(ZUS_KEY_COLBG) && !ZUSReadObject(ZUS_KEY_COLBAR) && !ZUSReadObject(ZUS_KEY_COLTEXT) && !ZUSReadObject(ZUS_KEY_COLACCENT)) {
            NSDictionary *curT = self.zusTheme ?: ZUSTheme();
            ZUSWriteSharedValue(ZUS_KEY_COLBG, ZUSHexFromColor(curT[@"bg"]));
            ZUSWriteSharedValue(ZUS_KEY_COLBAR, ZUSHexFromColor(curT[@"bar"]));
            ZUSWriteSharedValue(ZUS_KEY_COLTEXT, ZUSHexFromColor(curT[@"text"]));
            ZUSWriteSharedValue(ZUS_KEY_COLACCENT, ZUSHexFromColor(curT[@"accent"]));
        }
        ZUSWriteSharedValue(ZUS_KEY_THEME, row[@"preset"]);
        CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
        [self zu_refresh];
        // 1.4.8 chẩn đoán (anh báo chạm bộ nào không đổi bộ đó, log cũ
        // không có dòng nào ở điểm chạm): ghi giá trị vừa ghi + đọc lại
        // sau khi áp + preset mà theme của bảng đang giữ — một lần chạm
        // của anh chỉ đích danh mắt xích gãy.
        ZUSLog(@"theme: anh chạm bộ màu '%@' (preset %@) — đọc lại sau khi áp: preset=%d, theme bảng đang giữ preset=%@",
               row[@"title"], row[@"preset"], ZUSReadInt(ZUS_KEY_THEME, -1), self.zusTheme[@"preset"]);
    } else if ([kind isEqualToString:@"color"]) {
        self.zusColorKey = row[@"colkey"];
        UIColorPickerViewController *cp = [[UIColorPickerViewController alloc] init];
        cp.delegate = self;
        cp.supportsAlpha = NO;
        cp.selectedColor = row[@"color"];
        [self presentViewController:cp animated:YES completion:nil];
    }
}

- (void)colorPickerViewControllerDidFinish:(UIColorPickerViewController *)viewController {
    if (!self.zusColorKey) return;
    // 1.4.8: phần nào CHƯA từng lưu màu riêng thì gieo bằng màu của bộ
    // đang xem trước khi chuyển sang Tự chọn — chỉnh một phần không
    // còn làm ba phần còn lại nhảy về mặc định.
    NSDictionary *curT = self.zusTheme ?: ZUSTheme();
    NSArray *pairs = @[ @[ZUS_KEY_COLBG, @"bg"], @[ZUS_KEY_COLBAR, @"bar"], @[ZUS_KEY_COLTEXT, @"text"], @[ZUS_KEY_COLACCENT, @"accent"] ];
    for (NSArray *pr in pairs) {
        if ([pr[0] isEqualToString:self.zusColorKey]) continue;
        if (!ZUSReadObject(pr[0])) ZUSWriteSharedValue(pr[0], ZUSHexFromColor(curT[pr[1]]));
    }
    ZUSWriteSharedValue(self.zusColorKey, ZUSHexFromColor(viewController.selectedColor));
    ZUSWriteSharedValue(ZUS_KEY_THEME, @3);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
    ZUSLog(@"theme: anh chọn màu cho %@ = %@ — đọc lại sau khi áp: preset=%d",
           self.zusColorKey, ZUSHexFromColor(viewController.selectedColor), ZUSReadInt(ZUS_KEY_THEME, -1));
    self.zusColorKey = nil;
    [self zu_refresh];
}

// 1.4.19: đặt lại vị trí nút mắt — xoá vị trí đã lưu ở CẢ hai kho
// (ZUSWriteSharedValue ghi nil là xoá khoá ở file lẫn CFPreferences)
// nên lần mở chat sau nút về góc dưới phải mặc định; nút đang hiện
// ở đoạn chat phía sau bảng thì đưa về chỗ mặc định ngay.
- (void)zu_resetEyePosition {
    ZUSWriteSharedValue(ZUS_KEY_EYEPOSX, nil);
    ZUSWriteSharedValue(ZUS_KEY_EYEPOSY, nil);
    ZUSLog(@"nút mắt: anh đã đặt lại vị trí từ bảng — đã xoá vị trí đã lưu");
    @try {
        UIViewController *presenter = self.navigationController.presentingViewController;
        UIView *eye = [presenter.view viewWithTag:23125];
        if (eye && eye.superview) {
            UIView *host = eye.superview;
            CGPoint def = CGPointMake(host.bounds.size.width - 34.0, host.bounds.size.height - 128.0);
            def = ZUSEyeClampCenter(def, host);
            [UIView animateWithDuration:0.25 animations:^{ eye.center = def; }];
            [host bringSubviewToFront:eye];
        }
    } @catch (NSException *e) {}
    [self zus_showMessage:@"Đã đặt lại vị trí nút mắt. Mở đoạn chat là nút về góc dưới phải như ban đầu."];
}

- (void)zus_showMessage:(NSString *)msg {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"ZUS" message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)zus_backupContacts {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSString *summary = ZUSBackupContacts();
        dispatch_async(dispatch_get_main_queue(), ^{
            UIAlertController *a = [UIAlertController alertControllerWithTitle:@"ZUS" message:summary preferredStyle:UIAlertControllerStyleAlert];
            if (gZUSLastBackupFiles.count) {
                [a addAction:[UIAlertAction actionWithTitle:@"Chia sẻ file" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) {
                    NSMutableArray *urls = [NSMutableArray array];
                    for (NSString *f in gZUSLastBackupFiles) [urls addObject:[NSURL fileURLWithPath:f]];
                    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:urls applicationActivities:nil];
                    av.popoverPresentationController.sourceView = self.view;
                    [self presentViewController:av animated:YES completion:nil];
                }]];
            }
            [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:a animated:YES completion:nil];
        });
    });
}

- (void)zus_backupMessages {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSString *summary = ZUSBackupMessages();
        dispatch_async(dispatch_get_main_queue(), ^{
            UIAlertController *a = [UIAlertController alertControllerWithTitle:@"ZUS" message:summary preferredStyle:UIAlertControllerStyleAlert];
            if (gZUSLastMsgFiles.count) {
                [a addAction:[UIAlertAction actionWithTitle:@"Chia sẻ file" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) {
                    NSMutableArray *urls = [NSMutableArray array];
                    for (NSString *f in gZUSLastMsgFiles) [urls addObject:[NSURL fileURLWithPath:f]];
                    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:urls applicationActivities:nil];
                    av.popoverPresentationController.sourceView = self.view;
                    [self presentViewController:av animated:YES completion:nil];
                }]];
            }
            [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:a animated:YES completion:nil];
        });
    });
}

- (void)zus_backupCalls {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSString *summary = ZUSBackupCalls();
        dispatch_async(dispatch_get_main_queue(), ^{
            UIAlertController *a = [UIAlertController alertControllerWithTitle:@"ZUS" message:summary preferredStyle:UIAlertControllerStyleAlert];
            if (gZUSLastCallFiles.count) {
                [a addAction:[UIAlertAction actionWithTitle:@"Chia sẻ file" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) {
                    NSMutableArray *urls = [NSMutableArray array];
                    for (NSString *f in gZUSLastCallFiles) [urls addObject:[NSURL fileURLWithPath:f]];
                    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:urls applicationActivities:nil];
                    av.popoverPresentationController.sourceView = self.view;
                    [self presentViewController:av animated:YES completion:nil];
                }]];
            }
            [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:a animated:YES completion:nil];
        });
    });
}

- (void)zus_backupAll {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSString *summary = ZUSBackupAll();
        dispatch_async(dispatch_get_main_queue(), ^{
            UIAlertController *a = [UIAlertController alertControllerWithTitle:@"ZUS" message:summary preferredStyle:UIAlertControllerStyleAlert];
            if (gZUSLastAllFiles.count) {
                [a addAction:[UIAlertAction actionWithTitle:@"Chia sẻ file" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) {
                    NSMutableArray *urls = [NSMutableArray array];
                    for (NSString *f in gZUSLastAllFiles) [urls addObject:[NSURL fileURLWithPath:f]];
                    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:urls applicationActivities:nil];
                    av.popoverPresentationController.sourceView = self.view;
                    [self presentViewController:av animated:YES completion:nil];
                }]];
            }
            [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:a animated:YES completion:nil];
        });
    });
}

- (void)zus_showFriendChanges {
    id v = ZUSReadObject(ZUS_KEY_FRIENDCHG);
    if (![v isKindOfClass:[NSArray class]] || ![v count]) {
        [self zus_showMessage:@"Chưa ghi nhận thay đổi bạn bè nào. ZUS đối chiếu mỗi lần anh sao lưu danh bạ — lần sao lưu đầu tiên chỉ lưu mốc, từ lần thứ hai mới có thay đổi để báo."];
        return;
    }
    ZUSFriendChangesController *vc = [[ZUSFriendChangesController alloc] initWithStyle:UITableViewStyleGrouped];
    vc.zusChanges = v;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)zus_saveAvatarCover {
    ZUSSaveAvatarCover(self);
}

- (void)zus_restoreContacts {
    NSArray *files = ZUSBackupFileList();
    if (!files.count) {
        [self zus_showMessage:@"Chưa có bản sao lưu nào trong Documents của Zalo. Hãy 'Sao lưu danh bạ Zalo' trước."];
        return;
    }
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Chọn bản sao lưu để đối chiếu" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    df.dateFormat = @"dd/MM/yyyy HH:mm";
    for (NSString *path in files) {
        NSDictionary *attrs = [[NSFileManager defaultManager] attributesOfItemAtPath:path error:nil];
        NSString *when = [df stringFromDate:[attrs fileModificationDate] ?: [NSDate date]];
        NSData *data = [NSData dataWithContentsOfFile:path];
        id parsed = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
        NSString *cnt = [parsed isKindOfClass:[NSArray class]] ? [NSString stringWithFormat:@" — %lu bạn", (unsigned long)[parsed count]] : @"";
        NSString *title = [NSString stringWithFormat:@"%@ (%@%@)", [path lastPathComponent], when, cnt];
        [sheet addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) {
            dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
                NSArray *missing = ZUSMissingFriendsFromPath(path);
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (!missing) { [self zus_showMessage:@"Bản sao lưu không đọc được."]; return; }
                    if (!missing.count) { [self zus_showMessage:@"Danh bạ hiện tại khớp hoàn toàn với bản đã chọn — không thiếu ai."]; return; }
                    ZUSMissingFriendsController *vc = [[ZUSMissingFriendsController alloc] initWithStyle:UITableViewStyleGrouped];
                    vc.zusMissing = missing;
                    [self.navigationController pushViewController:vc animated:YES];
                });
            });
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    sheet.popoverPresentationController.sourceView = self.view;
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)zus_showVault {
    id v = ZUSReadObject(ZUS_KEY_VAULT);
    if (![v isKindOfClass:[NSArray class]] || ![v count]) {
        [self zus_showMessage:@"Kho đang trống. Khi có tin bị thu hồi mà ZUS chặn được và trích được nội dung, tin sẽ nằm ở đây."];
        return;
    }
    ZUSVaultController *vc = [[ZUSVaultController alloc] initWithStyle:UITableViewStyleGrouped];
    vc.zusEntries = v;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)zus_exportProfile {
    NSString *path = ZUSExportProfile();
    if (!path) { [self zus_showMessage:@"Xuất hồ sơ không thành công."]; return; }
    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:@[[NSURL fileURLWithPath:path]] applicationActivities:nil];
    av.popoverPresentationController.sourceView = self.view;
    [self presentViewController:av animated:YES completion:nil];
}

- (void)zus_importProfile {
    NSString *summary = ZUSImportProfile();
    [self zu_refresh];
    [self zus_showMessage:summary];
}

- (void)zu_showLog {
    ZUSLogViewController *vc = [[ZUSLogViewController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)zu_showCrashReports {
    ZUSCrashListController *vc = [[ZUSCrashListController alloc] initWithStyle:UITableViewStyleGrouped];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)zu_showDiag {
    NSNumber *cand = ZUSDiagRead(ZUS_DIAG_CANDIDATES);
    NSNumber *hooked = ZUSDiagRead(ZUS_DIAG_HOOKED);
    NSNumber *skipped = ZUSDiagRead(ZUS_DIAG_SKIPPED);
    NSNumber *blockedRead = ZUSDiagRead(ZUS_DIAG_BLOCKED_READ);
    NSNumber *blockedType = ZUSDiagRead(ZUS_DIAG_BLOCKED_TYPE);
    NSNumber *blockedDeliv = ZUSDiagRead(ZUS_DIAG_BLOCKED_DELIV);
    NSNumber *blockedRecall = ZUSDiagRead(ZUS_DIAG_BLOCKED_RECALL);
    NSString *last = ZUSDiagRead(ZUS_DIAG_LAST);
    NSString *scan = ZUSDiagRead(ZUS_DIAG_SCAN);
    NSString *ctor = ZUSDiagRead(ZUS_DIAG_CTOR);
    NSNumber *friends = ZUSDiagRead(ZUS_DIAG_FRIENDS);
    NSString *friendsrc = ZUSDiagRead(ZUS_DIAG_FRIENDSRC);
    NSString *msg;
    if (!cand && !hooked) {
        msg = ctor.length
            ? [NSString stringWithFormat:@"Tweak ĐÃ nạp vào Zalo lúc %@ nhưng chưa quét được dữ liệu.\n\nVào một đoạn chat bất kỳ, đợi vài giây rồi kiểm tra lại.", ctor]
            : @"Tweak CHƯA từng nạp vào Zalo (không có mốc nạp).";
    } else {
        msg = [NSString stringWithFormat:
            @"Đã nạp vào Zalo: %@\nLần quét gần nhất: %@\nỨng viên tìm thấy: %@\nĐã móc thành công: %@\nBỏ qua (kiểu dữ liệu không an toàn): %@\nĐã chặn 'đã xem': %@ lần\nĐã chặn 'đang nhập': %@ lần\nĐã chặn 'đã nhận': %@ lần\nĐã chặn 'thu hồi': %@ lần\nSự kiện gần nhất: %@\nBạn bè đã sao lưu: %@ (nguồn: %@)",
            ctor.length ? ctor : @"—", scan ?: @"—", cand ?: @0, hooked ?: @0, skipped ?: @0,
            blockedRead ?: @0, blockedType ?: @0, blockedDeliv ?: @0, blockedRecall ?: @0,
            last.length ? last : @"—", friends ?: @0, friendsrc.length ? friendsrc : @"—"];
    }
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Trạng thái dò" message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    if ([view isKindOfClass:[UITableViewHeaderFooterView class]])
        ((UITableViewHeaderFooterView *)view).textLabel.textColor = [self.zusTheme[@"text"] colorWithAlphaComponent:0.55];
}

- (void)tableView:(UITableView *)tableView willDisplayFooterView:(UIView *)view forSection:(NSInteger)section {
    if ([view isKindOfClass:[UITableViewHeaderFooterView class]])
        ((UITableViewHeaderFooterView *)view).textLabel.textColor = [self.zusTheme[@"text"] colorWithAlphaComponent:0.55];
}

- (void)zus_openActivation {
    ZUSShowActivationPopup();
}

// Hết hạn dùng thử: phủ một lớp mờ lên bảng (nhìn thấy mà không dùng
// được) kèm nút kích hoạt ở giữa. Thanh điều hướng nằm ngoài view nên
// nút đóng bảng vẫn bấm được; Zalo không bị ảnh hưởng gì.
- (void)zus_updateLicenseVeil {
    UIView *old = [self.view viewWithTag:23199];
    if (gLicenseState == 1) { [old removeFromSuperview]; return; }
    if (old) return;
    UIVisualEffectView *veil = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial]];
    veil.tag = 23199;
    veil.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:veil];
    [NSLayoutConstraint activateConstraints:@[
        [veil.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [veil.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [veil.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [veil.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
    ]];
    UILabel *lab = [[UILabel alloc] init];
    lab.text = @"ZUS chưa kích hoạt";
    lab.font = [UIFont boldSystemFontOfSize:20];
    lab.textAlignment = NSTextAlignmentCenter;
    lab.translatesAutoresizingMaskIntoConstraints = NO;
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"Kích hoạt ZUS" forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:17];
    [btn addTarget:self action:@selector(zus_openActivation) forControlEvents:UIControlEventTouchUpInside];
    btn.translatesAutoresizingMaskIntoConstraints = NO;
    [veil.contentView addSubview:lab];
    [veil.contentView addSubview:btn];
    [NSLayoutConstraint activateConstraints:@[
        [lab.centerXAnchor constraintEqualToAnchor:veil.contentView.centerXAnchor],
        [lab.centerYAnchor constraintEqualToAnchor:veil.contentView.centerYAnchor constant:-30],
        [btn.centerXAnchor constraintEqualToAnchor:veil.contentView.centerXAnchor],
        [btn.topAnchor constraintEqualToAnchor:lab.bottomAnchor constant:16],
    ]];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    // 1.4.37: bảng cứ hiện lên là cờ "đang hiện" phải
    // bật — kể cả lúc quay lại từ trang con của bảng
    // (viewDidDisappear khi bị đẩy che không tắt cờ,
    // nhưng bật lại ở đây cho chắc hai lớp).
    gZUSPanelUp = YES;
    if (self.navigationController) gZUSPanelRootView = self.navigationController.view;
    [self zus_updateLicenseVeil];
    if (gLicenseState != 1) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            if (gLicenseState != 1) ZUSShowActivationPopup();
        });
    }
}

@end

static void ZUSDownloadMedia(NSString *urlStr, BOOL isVideo, UIViewController *fromVC);
static void ZUSTranslateText(NSString *text);
static char kZUSMediaLPAssoc;

// Trích thông tin media/văn bản từ model của một tin nhắn: quét mọi
// thuộc tính chuỗi của model, phân loại video/ảnh theo đuôi file và tên
// khoá; ghi bản đồ thuộc tính một lần cho mỗi lớp model để hiệu chỉnh.
static NSDictionary *ZUSExtractMediaInfo(__unsafe_unretained id model) {
    NSMutableDictionary *info = [@{@"videos": [NSMutableArray array], @"photos": [NSMutableArray array], @"text": @""} mutableCopy];
    if (!model) return info;
    static NSMutableSet *loggedClasses = nil;
    if (!loggedClasses) loggedClasses = [NSMutableSet set];
    NSString *cn = NSStringFromClass([model class]);
    NSMutableArray *propNames = [NSMutableArray array];
    unsigned pc = 0;
    objc_property_t *pl = class_copyPropertyList([model class], &pc);
    for (unsigned i = 0; i < pc; i++) [propNames addObject:@(property_getName(pl[i]))];
    free(pl);
    if (![loggedClasses containsObject:cn]) {
        [loggedClasses addObject:cn];
        ZUSLog(@"media: lớp model %@ — thuộc tính: %@", cn, [propNames componentsJoinedByString:@", "]);
    }
    NSArray *textKeys = @[@"content", @"text", @"messageText", @"message", @"title"];
    for (NSString *k in textKeys) {
        id v = nil;
        @try { v = [model valueForKey:k]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]] && [v length]) { info[@"text"] = v; break; }
    }
    for (NSString *k in propNames) {
        id v = nil;
        @try { v = [model valueForKey:k]; } @catch (NSException *e) {}
        NSString *urlStr = nil;
        if ([v isKindOfClass:[NSString class]] && [v hasPrefix:@"http"]) urlStr = v;
        else if ([v isKindOfClass:[NSURL class]]) urlStr = [(NSURL *)v absoluteString];
        if (!urlStr) continue;
        NSString *low = [urlStr lowercaseString];
        NSString *lk = [k lowercaseString];
        BOOL isVideo = [low containsString:@".mp4"] || [low containsString:@".mov"] || [low containsString:@".m3u8"] || [lk containsString:@"video"];
        BOOL isPhoto = [low containsString:@".jpg"] || [low containsString:@".jpeg"] || [low containsString:@".png"] || [low containsString:@".webp"] || [lk containsString:@"photo"] || [lk containsString:@"image"];
        if (isVideo) [info[@"videos"] addObject:@{@"url": urlStr, @"key": k}];
        else if (isPhoto) [info[@"photos"] addObject:@{@"url": urlStr, @"key": k}];
    }
    return info;
}

static void ZUSPromptUnlock(UIViewController *vc, UIView *veil);

// ----- 1.3.3: tìm cửa sổ chính + thanh tab (dùng chung) -----
// Log 1.3.2 chốt: recognizer gắn trên UITabBar không bao giờ cháy —
// cái chạm không tới được thanh thật (Zalo phủ lớp riêng lên trên).
// Từ 1.3.3: gắn thêm "tai nghe" ấn-giữ lên các lớp BAO NGOÀI thanh tab
// (view cha của thanh + cửa sổ chính), lọc theo vị trí chạm.
static UIWindow *ZUSKeyWindow(void) {
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w.isKeyWindow) return w;
    }
    return nil;
}

static UITabBar *ZUSFindTabBar(UIWindow *win, NSString **howOut) {
    if (howOut) *howOut = nil;
    if (!win) return nil;
    UIViewController *root = win.rootViewController;
    if ([root isKindOfClass:[UITabBarController class]]) {
        if (howOut) *howOut = @"UITabBarController gốc";
        return ((UITabBarController *)root).tabBar;
    }
    NSMutableArray *stack = [NSMutableArray arrayWithObject:win];
    while (stack.count) {
        UIView *v = stack.lastObject;
        [stack removeLastObject];
        if ([v isKindOfClass:[UITabBar class]]) { if (howOut) *howOut = @"quét cây view"; return (UITabBar *)v; }
        for (UIView *sub in v.subviews) [stack addObject:sub];
    }
    return nil;
}

// Hình chữ nhật vùng thanh tab quy về hệ toạ độ của `view`.
// 1.3.4 sửa vụ ấn-giữ "bị chệch xuống dưới" anh báo: (a) tìm thanh trong
// cửa sổ CỦA CHÍNH view thay vì luôn theo key window — key window lệch
// (bàn phím / cửa sổ phủ) là điều kiện cùng-cửa-sổ trượt, rơi về dự phòng;
// (b) vùng nhận neo theo PHẦN NỘI DUNG của thanh (chiều cao trừ dải
// safe-area đáy 34pt trống không icon trên máy tai thỏ), nới 10pt lên trên
// và phủ xuống hết đáy — bản cũ nới đối xứng quanh cả khung 83pt nên tâm
// vùng nhận thấp hơn tâm icon khoảng 17pt; (c) dải dự phòng tính đúng
// chiều cao thanh thật thay cho 64pt cố định (trên máy tai thỏ hụt mất
// 19pt phần trên của thanh, ấn nửa trên icon là trượt).
static CGRect ZUSTabBarRectInView(UIView *view) {
    if (!view) return CGRectZero;
    UIWindow *win = view.window ?: ZUSKeyWindow();
    UITabBar *bar = win ? ZUSFindTabBar(win, nil) : nil;
    if (bar && bar.window && view.window && bar.window == view.window) {
        CGRect r = [bar convertRect:bar.bounds toView:view];
        if (r.size.width > 10 && r.size.height > 10) {
            CGFloat bottomInset = bar.safeAreaInsets.bottom;
            if (bottomInset < 0) bottomInset = 0;
            CGFloat maxInset = r.size.height - 44;
            if (maxInset < 0) maxInset = 0;
            if (bottomInset > maxInset) bottomInset = maxInset;
            CGFloat contentH = r.size.height - bottomInset;
            return CGRectMake(r.origin.x - 6, r.origin.y - 10, r.size.width + 12, contentH + 10 + bottomInset);
        }
    }
    CGRect b = view.bounds;
    CGFloat stripH = 49 + view.safeAreaInsets.bottom + 12;
    if (stripH > b.size.height) stripH = b.size.height;
    return CGRectMake(0, b.size.height - stripH, b.size.width, stripH);
}

// 1.3.2: trình bày bảng ZUS qua MỘT đường chung. Log 1.3.1: ấn-giữ đã
// gắn mà bảng không hiện, handler cũ không ghi log nên không biết tịt
// ở bước nào. Từ bản này mọi bước đều ghi log, và nếu VC tìm theo
// responder không dùng được (không thuộc cửa sổ nào) thì dự phòng qua
// VC trên cùng của cửa sổ chính.
static void ZUSPresentPanel(UIViewController *vc, NSString *via) {
    @try {
        // 1.4.37: CHỐT CHẶN MỞ TRÙNG ở mọi đường vào
        // (ấn-giữ lớp ngoài / ấn-giữ trên thanh / nút
        // trong chat — cả ba đều chảy về đây): bảng
        // đang hiện thật (gốc view còn trong cửa sổ)
        // thì bỏ qua, không hiện lần hai chồng lên
        // nữa. Cờ sót (gốc view đã rời cửa sổ mà cờ
        // chưa kịp tắt) thì tự dọn rồi đi tiếp.
        if (gZUSPanelUp) {
            if (gZUSPanelRootView && gZUSPanelRootView.window) {
                ZUSLog(@"bảng ZUS: bảng đang hiện — bỏ qua yêu cầu mở trùng (qua %@)", via);
                return;
            }
            gZUSPanelUp = NO;
            gZUSPanelRootView = nil;
        }
        UIViewController *host = vc;
        if (!host || !host.view.window) {
            UIViewController *top = ZUSTopVC();
            if (top) {
                ZUSLog(@"bảng ZUS: %@ — VC theo responder không dùng được, dự phòng qua VC trên cùng (%@)", via, NSStringFromClass([top class]));
                host = top;
            }
        }
        if (!host) { ZUSLog(@"bảng ZUS: %@ — KHÔNG tìm được màn hình nào để hiện bảng", via); return; }
        // 1.3.3: nhiều tai nghe ấn-giữ có thể cùng cháy cho một lần ấn —
        // bảng đang mở sẵn thì bỏ qua lần gọi trùng.
        UIViewController *walk = host;
        for (;;) {
            UIViewController *cand = [walk isKindOfClass:[UINavigationController class]] ? ((UINavigationController *)walk).viewControllers.firstObject : walk;
            if ([cand isKindOfClass:[ZUSSettingsController class]]) { ZUSLog(@"bảng ZUS: %@ — bảng đang mở sẵn, bỏ qua lần gọi trùng", via); return; }
            if (!walk.presentedViewController) break;
            walk = walk.presentedViewController;
        }
        host = walk;
        ZUSSettingsController *panel = [[ZUSSettingsController alloc] init];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:panel];
        // 1.4.8: bảng chiếm trọn màn hình và NẮM quyền hiển thị thanh
        // trạng thái — thiếu hai dòng này thì preferredStatusBarStyle
        // của bảng (chữ trắng/đen theo theme) không có hiệu lực, vì
        // dạng trình bày mặc định để quyền đó cho màn hình phía sau.
        nav.modalPresentationStyle = UIModalPresentationFullScreen;
        nav.modalPresentationCapturesStatusBarAppearance = YES;
        [host presentViewController:nav animated:YES completion:nil];
        // 1.4.37: bật cờ "bảng đang hiện" + giữ gốc
        // view của nav bao bảng cho bộ lọc chạm.
        gZUSPanelUp = YES;
        gZUSPanelRootView = nav.view;
        ZUSLog(@"bảng ZUS: %@ — đã gọi hiện bảng từ %@", via, NSStringFromClass([host class]));
    } @catch (NSException *e) { ZUSLog(@"bảng ZUS: %@ — lỗi hiện bảng: %@", via, e.name); }
}

// 1.4.18: trạng thái kéo của nút mắt (tâm lúc bắt đầu kéo + cờ đang kéo),
// gắn lên chính nút bằng associated object như các assoc khác của ZUS.
static char kZUSEyeStartAssoc;
static char kZUSEyeDragAssoc;

// 1.4.19: vùng an toàn cho tâm nút mắt trong khung chat. Bản 1.4.18
// kẹp tâm nút cách mép khung 24pt nên kéo lên đỉnh là nút chui sau
// thanh tiêu đề của Zalo (vùng chết: không thấy, không chạm được).
// Nay tâm nút luôn nằm dưới thanh trạng thái + thanh tiêu đề và
// trên thanh nhập + home indicator. Lúc viewWillAppear,
// safeAreaInsets có thể chưa kịp tính (bằng 0) nên lấy max với
// hằng số sàn đã đối chiếu máy anh (thanh trên ~91pt, dưới ~62pt).
static CGRect ZUSEyeSafeRect(UIView *host) {
    CGFloat W = host.bounds.size.width, H = host.bounds.size.height;
    UIEdgeInsets sa = host.safeAreaInsets;
    CGFloat top = MAX(sa.top, 91.0);
    CGFloat bottom = MAX(sa.bottom, 62.0);
    CGFloat half = 22.0;
    CGFloat minX = half + 2.0, maxX = W - half - 2.0;
    CGFloat minY = top + half, maxY = H - bottom - half;
    if (maxX < minX) { minX = W / 2.0; maxX = minX; }
    if (maxY < minY) { minY = H / 2.0; maxY = minY; }
    return CGRectMake(minX, minY, maxX - minX, maxY - minY);
}
static CGPoint ZUSEyeClampCenter(CGPoint c, UIView *host) {
    CGRect r = ZUSEyeSafeRect(host);
    return CGPointMake(MAX(r.origin.x, MIN(r.origin.x + r.size.width, c.x)),
                       MAX(r.origin.y, MIN(r.origin.y + r.size.height, c.y)));
}

@interface ZUSInAppHandler : NSObject <UIGestureRecognizerDelegate>
- (void)zu_openSettings:(id)sender;
- (void)zu_openSettingsFromGesture:(UILongPressGestureRecognizer *)g;
- (void)zu_openSettingsFromParentGesture:(UILongPressGestureRecognizer *)g;
- (void)zu_unlockTap:(UITapGestureRecognizer *)g;
- (void)zu_mediaLongPress:(UILongPressGestureRecognizer *)g;
- (void)zu_eyePan:(UIPanGestureRecognizer *)g;
@end

@implementation ZUSInAppHandler

- (void)zu_openSettings:(id)sender {
    UIResponder *r = (UIResponder *)sender;
    UIViewController *vc = nil;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) { vc = (UIViewController *)r; break; }
        r = [r nextResponder];
    }
    if (!vc) ZUSLog(@"bảng ZUS: nút trong chat — không tìm thấy VC theo responder, sẽ dùng đường dự phòng");
    ZUSPresentPanel(vc, @"nút trong chat");
}

// 1.4.18 (anh chốt): nút mắt kéo thả được. Chạm nhẹ vẫn mở bảng qua
// TouchUpInside như cũ — recognizer kéo chỉ nhận khi ngón tay di chuyển
// thật (quá ngưỡng 8pt); kéo tự do trong khung chat, có chặn không cho
// nút lọt ra ngoài; thả ra thì nút dính vào mép trái/phải gần nhất và
// LƯU vị trí (tỉ lệ tâm nút) để mọi đoạn chat sau đều mở đúng chỗ đó.
- (void)zu_eyePan:(UIPanGestureRecognizer *)g {
    UIView *b = g.view;
    UIView *host = b.superview;
    if (!b || !host) return;
    if (g.state == UIGestureRecognizerStateBegan) {
        objc_setAssociatedObject(b, &kZUSEyeStartAssoc, [NSValue valueWithCGPoint:b.center], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(b, &kZUSEyeDragAssoc, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [host bringSubviewToFront:b];
    } else if (g.state == UIGestureRecognizerStateChanged) {
        CGPoint t = [g translationInView:host];
        BOOL dragging = [objc_getAssociatedObject(b, &kZUSEyeDragAssoc) boolValue];
        if (!dragging) {
            if ((t.x * t.x + t.y * t.y) < 64.0) return; // chưa qua ngưỡng 8pt — vẫn tính là chạm
            dragging = YES;
            objc_setAssociatedObject(b, &kZUSEyeDragAssoc, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        CGPoint start = [objc_getAssociatedObject(b, &kZUSEyeStartAssoc) CGPointValue];
        // 1.4.19: kẹp theo vùng an toàn — kéo tới đâu nút cũng
        // không chui được sau thanh tiêu đề / thanh nhập nữa.
        b.center = ZUSEyeClampCenter(CGPointMake(start.x + t.x, start.y + t.y), host);
    } else if (g.state == UIGestureRecognizerStateEnded || g.state == UIGestureRecognizerStateCancelled) {
        BOOL dragging = [objc_getAssociatedObject(b, &kZUSEyeDragAssoc) boolValue];
        objc_setAssociatedObject(b, &kZUSEyeDragAssoc, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        if (!dragging) return;
        CGFloat half = b.bounds.size.width / 2.0;
        CGFloat W = host.bounds.size.width;
        CGFloat H = host.bounds.size.height;
        CGFloat targetX = (b.center.x < W / 2.0) ? (half + 6.0) : (W - half - 6.0);
        [UIView animateWithDuration:0.25 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
            b.center = ZUSEyeClampCenter(CGPointMake(targetX, b.center.y), host);
        } completion:^(BOOL finished) {
            if (W > 0 && H > 0) {
                ZUSWriteSharedValue(ZUS_KEY_EYEPOSX, @(b.center.x / W));
                ZUSWriteSharedValue(ZUS_KEY_EYEPOSY, @(b.center.y / H));
                ZUSLog(@"nút mắt: đã lưu vị trí (x=%.3f, y=%.3f)", b.center.x / W, b.center.y / H);
            }
        }];
    }
}

// 1.1.1 (anh chốt): ấn giữ trên thanh tab dưới đáy Zalo cũng mở bảng này.
// Chỉ chạy ở trạng thái Began (một lần mỗi lần ấn giữ), rung nhẹ xác nhận,
// và tự nạp lại cài đặt ngay trước khi quyết định — công tắc đã tắt là
// ấn giữ không làm gì cả.
- (void)zu_openSettingsFromGesture:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    ZUSLog(@"ấn-giữ tab: đã nhận ấn giữ trên %@ — bắt đầu mở bảng", NSStringFromClass([g.view class]));
    ZUSLoadPrefs();
    if (!gLongPressTab) { ZUSLog(@"ấn-giữ tab: công tắc ấn-giữ đang TẮT trong cài đặt — bỏ qua"); return; }
    UIImpactFeedbackGenerator *fb = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [fb impactOccurred];
    UIResponder *r = (UIResponder *)g.view;
    UIViewController *vc = nil;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) { vc = (UIViewController *)r; break; }
        r = [r nextResponder];
    }
    if (!vc) ZUSLog(@"ấn-giữ tab: không tìm thấy VC theo responder, sẽ dùng đường dự phòng");
    else ZUSLog(@"ấn-giữ tab: VC theo responder là %@", NSStringFromClass([vc class]));
    ZUSPresentPanel(vc, @"ấn-giữ tab");
}

// 1.3.3: đường ấn-giữ từ các lớp BAO NGOÀI thanh tab (view cha / cửa sổ
// chính). Delegate đã lọc sẵn: chỉ chạm trong vùng thanh tab mới tới
// đây. Không dò VC theo responder (từ cửa sổ đi không tới VC) — để
// ZUSPresentPanel tự dự phòng qua VC trên cùng.
- (void)zu_openSettingsFromParentGesture:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    ZUSLog(@"ấn-giữ tab: đã nhận ấn giữ trên lớp ngoài %@ — bắt đầu mở bảng", NSStringFromClass([g.view class]));
    ZUSLoadPrefs();
    if (!gLongPressTab) { ZUSLog(@"ấn-giữ tab: công tắc ấn-giữ đang TẮT trong cài đặt — bỏ qua"); return; }
    UIImpactFeedbackGenerator *fb = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [fb impactOccurred];
    ZUSPresentPanel(nil, @"ấn-giữ tab (lớp ngoài)");
}

// 1.3.3: delegate của các tai nghe lớp ngoài — chỉ nhận chạm nằm trong
// vùng thanh tab dưới đáy; vùng khác của màn hình thì không nhận diện,
// để ấn-giữ đọc tin nhắn / xem ảnh không bị ảnh hưởng.
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gr shouldReceiveTouch:(UITouch *)touch {
    // 1.4.37: bảng ZUS ĐANG HIỆN thì tai nghe ấn-giữ
    // (cả lớp ngoài lẫn trên thanh tab — delegate này
    // nay phục vụ cả hai) không nhận bất kỳ chạm nào:
    // log 1.4.36 cho thấy chạm ngay trên bảng (vùng
    // đáy của bảng trùng dải thanh tab) vẫn bị NHẬN
    // rồi hiện bảng lần hai chồng lên bản đang mở.
    // Hai lớp chặn: cờ đang-hiện còn hiệu lực (gốc
    // view của bảng còn trong cửa sổ), và chính cái
    // chạm rơi vào cây view của bảng.
    {
        BOOL panelLive = gZUSPanelUp && gZUSPanelRootView && gZUSPanelRootView.window;
        BOOL inPanel = NO;
        if (gZUSPanelRootView) {
            for (UIView *p = touch.view; p; p = p.superview) {
                if (p == gZUSPanelRootView) { inPanel = YES; break; }
            }
        }
        if (panelLive || inPanel) {
            if (gZUSPanelRejectLog < 6) {
                gZUSPanelRejectLog++;
                ZUSLog(@"ấn-giữ tab: bỏ chạm — bảng ZUS đang hiện (lần %d)", gZUSPanelRejectLog);
            }
            return NO;
        }
    }
    // 1.4.31 FIX-1: chạm nằm trong thanh nhập của đoạn chat
    // (hoặc trúng lớp khoá gửi / nút phủ đếm ngược) thì tai
    // nghe lớp ngoài KHÔNG được nhận — bản cũ nhận mọi chạm
    // trong dải 95pt dưới đáy nên ấn giữ 2 giây để mở khoá
    // gửi bị tai nghe này cướp ở 0,5 giây, bật bảng ZUS thay
    // vì mở khoá (log máy anh 2026-12-04). Chạm ở vùng thanh
    // tab thật ngoài đoạn chat không đi qua các lớp này nên
    // hành vi cũ giữ nguyên.
    {
        static int gTabRejectLog = 0;
        BOOL inChatBar = NO;
        for (UIView *p = touch.view; p; p = p.superview) {
            if (p.tag == 0x5A554C4B || p.tag == 0x5A554344) { inChatBar = YES; break; }
            NSString *pcn = NSStringFromClass([p class]);
            if ([pcn isEqualToString:@"KBChatInputComponentView"] || [pcn isEqualToString:@"KBToolbarView"]) { inChatBar = YES; break; }
        }
        if (inChatBar) {
            if (gTabRejectLog < 10) {
                gTabRejectLog++;
                ZUSLog(@"ấn-giữ tab: bỏ chạm lần %d — chạm nằm trong thanh nhập đoạn chat (vùng khoá gửi/đếm ngược), không mở bảng", gTabRejectLog);
            }
            return NO;
        }
    }
    @try {
        UIView *host = gr.view;
        if (!host) return NO;
        CGRect barRect = ZUSTabBarRectInView(host);
        if (CGRectIsEmpty(barRect)) return NO;
        CGPoint pt = [touch locationInView:host];
        BOOL inside = CGRectContainsPoint(barRect, pt);
        // 1.3.4: ghi log 30 lần chạm thử đầu ở vùng 150pt dưới đáy (điểm
        // chạm + vùng nhận + nhận/bỏ) để đối chiếu cảm giác lệch trên máy
        // thật bằng số, không đoán nữa.
        if (pt.y >= host.bounds.size.height - 150 && gZUSTabTouchLogCount < 30) {
            gZUSTabTouchLogCount++;
            ZUSLog(@"ấn-giữ tab: chạm thử %d tại (%.0f, %.0f) trên %@, vùng nhận %@ -> %@", gZUSTabTouchLogCount, pt.x, pt.y, NSStringFromClass([host class]), NSStringFromCGRect(barRect), inside ? @"NHẬN" : @"bỏ");
        }
        return inside;
    } @catch (NSException *e) { return NO; }
}

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer {
    return YES; // không giành chạm với recognizer của Zalo
}

- (void)zu_unlockTap:(UITapGestureRecognizer *)g {
    UIView *veil = g.view;
    UIResponder *r = veil;
    UIViewController *vc = nil;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) { vc = (UIViewController *)r; break; }
        r = [r nextResponder];
    }
    if (vc && veil) ZUSPromptUnlock(vc, veil);
}

- (void)zu_mediaLongPress:(UILongPressGestureRecognizer *)g {
    if (g.state != UIGestureRecognizerStateBegan) return;
    UIView *scroll = g.view;
    CGPoint pt = [g locationInView:scroll];
    id cell = nil;
    if ([scroll isKindOfClass:[UITableView class]]) {
        NSIndexPath *ip = [(UITableView *)scroll indexPathForRowAtPoint:pt];
        if (ip) cell = [(UITableView *)scroll cellForRowAtIndexPath:ip];
    } else if ([scroll isKindOfClass:[UICollectionView class]]) {
        NSIndexPath *ip = [(UICollectionView *)scroll indexPathForItemAtPoint:pt];
        if (ip) cell = [(UICollectionView *)scroll cellForItemAtIndexPath:ip];
    }
    if (!cell) { ZUSLog(@"media: ấn-giữ không trúng ô nào"); return; }
    static NSMutableSet *loggedCells = nil;
    if (!loggedCells) loggedCells = [NSMutableSet set];
    NSString *ccn = NSStringFromClass([cell class]);
    if (![loggedCells containsObject:ccn]) {
        [loggedCells addObject:ccn];
        ZUSLog(@"media: lớp ô tin nhắn: %@", ccn);
    }
    id model = nil;
    NSArray *mk = @[@"message", @"messageModel", @"model", @"item", @"data", @"entity", @"msg", @"contentModel", @"messageEntity", @"cellModel", @"viewModel"];
    for (NSString *k in mk) {
        @try { model = [cell valueForKey:k]; } @catch (NSException *e) {}
        if (model) break;
    }
    if (!model) {
        ZUSLog(@"media: chưa lấy được model từ ô %@ — %lu khoá ứng viên đều trượt", ccn, (unsigned long)mk.count);
        return;
    }
    NSDictionary *info = ZUSExtractMediaInfo(model);
    UIResponder *r = scroll;
    UIViewController *vc = nil;
    while (r) {
        if ([r isKindOfClass:[UIViewController class]]) { vc = (UIViewController *)r; break; }
        r = [r nextResponder];
    }
    if (!vc) return;
    UIImpactFeedbackGenerator *fb = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [fb impactOccurred];
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"ZUS" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSDictionary *vd in info[@"videos"]) {
        NSString *u = vd[@"url"];
        NSString *low = [u lowercaseString];
        NSString *label = [low containsString:@"1080"] ? @"1080p (Full HD)" : [low containsString:@"720"] ? @"720p (HD)" : [low containsString:@"480"] ? @"480p" : [low containsString:@"360"] ? @"360p" : @"bản có sẵn";
        [sheet addAction:[UIAlertAction actionWithTitle:[NSString stringWithFormat:@"Tải video — %@", label] style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { ZUSDownloadMedia(u, YES, vc); }]];
    }
    NSArray *photos = info[@"photos"];
    if (photos.count) {
        NSDictionary *best = photos[0];
        for (NSDictionary *ph in photos) {
            NSString *lk = [ph[@"key"] lowercaseString];
            if ([lk containsString:@"origin"] || [lk containsString:@"full"] || [lk containsString:@"large"]) { best = ph; break; }
        }
        NSString *u = best[@"url"];
        [sheet addAction:[UIAlertAction actionWithTitle:@"Tải ảnh gốc" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { ZUSDownloadMedia(u, NO, vc); }]];
    }
    NSString *text = info[@"text"];
    if (text.length)
        [sheet addAction:[UIAlertAction actionWithTitle:@"Dịch tin nhắn" style:UIAlertActionStyleDefault handler:^(UIAlertAction *a) { ZUSTranslateText(text); }]];
    if (!sheet.actions.count) {
        ZUSLog(@"media: model %@ không trích được media/văn bản nào", NSStringFromClass([model class]));
        return;
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:nil]];
    sheet.popoverPresentationController.sourceView = scroll;
    sheet.popoverPresentationController.sourceRect = CGRectMake(pt.x, pt.y, 1, 1);
    [vc presentViewController:sheet animated:YES completion:nil];
}

@end


// ================= 1.4.29: GỬI AN TOÀN & LÀM MỜ =================
// Ba tính năng anh chốt 2026-12-04: (F1) khoá gửi nhầm, (F2)
// làm mờ tin nhắn người chỉ định + Face ID, (F3) gửi đếm
// ngược. Cả ba mặc định TẮT, mỗi tính năng một công tắc riêng
// ở bảng ZUS (mục "Gửi an toàn & làm mờ"); mọi đường đều
// thoát sớm khi công tắc tương ứng tắt. Kỷ luật như các vòng
// trước: vùng này CHỈ CHÈN THÊM — điểm bám vào luồng chat là
// một lời gọi trong ZUSChatViewWillAppear (cùng điểm nút
// mắt/khoá đoạn vẫn dùng) và hai móc RIÊNG của F2 trên
// ALChatTableItemCell (kiểm tra chữ ký trước khi móc như lớp
// viết-lại; chuỗi orig: móc này -> móc viết-lại -> gốc, mỗi
// tầng gọi orig đúng một lần). F3 KHÔNG móc hàm gửi nào —
// cơ chế phủ nút: đặt một nút trong suốt của mình đè đúng
// lên nút gửi thật của Zalo và tự bấm lại nút thật khi hết
// giờ, nên cửa gửi chưa dò ra cũng không thành vấn đề.

// Dùng lại bộ kiểm tra chữ ký của lớp viết-lại 1.4.26 (định
// nghĩa ở vùng viết-lại phía dưới) — khai báo trước (#29).
static BOOL ZUSRewriteShapeOK(Method m, int totalArgs, const char *argTypes, char expectReturn);

static NSString *gSLUnlockedThread = nil;   // F1: đoạn đã mở khoá gửi cho lần vào này
static NSString *gSLLastThread = nil;       // F1: đoạn vừa xử lý (đổi đoạn là khoá lại)
static BOOL gSLBarMissLogged = NO;          // F1: log "không thấy thanh nhập" 1 lần/phiên
static __weak UIViewController *gFeatureChatVC = nil; // màn hình chat hiện tại (F3 dùng)
static NSTimer *gCDTimer = nil;             // F3: đồng hồ đếm (nil = đang không đếm)
static int gCDRemaining = 0;                // F3: số giây còn lại
static NSString *gCDText = nil;             // F3: nội dung tin đang giữ
static NSString *gCDThread = nil;           // F3: đoạn của tin đang giữ
static __weak UIButton *gCDOverlay = nil;   // F3: nút phủ đang hiển thị số
static __weak UITextView *gCDTextView = nil; // F3: ô nhập của tin đang giữ
static __weak UIButton *gCDRealButton = nil; // F3: nút gửi thật gần nhất
static __weak UIView *gCDRootView = nil;     // F3 (1.4.39): gốc view đang chứa nút phủ — thanh nhập bám theo bàn phím nên gốc không còn là vc.view
static id gCDObserverToken = nil;           // F3: token quan sát đổi chữ trong ô nhập
static id gCDObserverTokenF = nil;          // 1.4.37: token quan sát đổi chữ của UITextField
static BOOL gCDObserverArmed = NO;          // F3: đã đăng ký quan sát hay chưa
static char kZUSCDTextViewAssoc;            // F3: ô nhập gắn trên nút phủ
static char kZUSCDButtonAssoc;              // F3: nút gửi thật gắn trên nút phủ

// Bộ nhận thao tác chạm cho cả ba tính năng (mẫu ZUSInAppHandler).
@interface ZUSFeatureHandler : NSObject
- (void)zus_sendLockTouchDown:(UIControl *)sender;
- (void)zus_sendLockTouchUp:(UIControl *)sender;
- (void)zus_sendLockUnlockTimer:(NSTimer *)t;
- (void)zus_countdownTap:(UIButton *)sender;
- (void)zus_listLongPressObserved:(UIGestureRecognizer *)gr;
- (void)zus_listMenuToggleTap:(UITapGestureRecognizer *)gr;
- (void)zus_listServePoll:(NSTimer *)t;
@end

static ZUSFeatureHandler *ZUSFeatureHandlerShared(void) {
    static ZUSFeatureHandler *h = nil;
    if (!h) h = [[ZUSFeatureHandler alloc] init];
    return h;
}

// Đọc cờ cài riêng theo đoạn chat trong kho perChat (khoá
// @"locksend" / @"blurchat" do bảng ZUS ghi).
static BOOL ZUSPerChatBool(NSString *tid, NSString *pkey) {
    if (!tid.length) return NO;
    id v = gPerChat[tid][pkey];
    return [v isKindOfClass:[NSNumber class]] ? [v boolValue] : NO;
}

// ----- Thanh nhập của màn hình chat (dùng chung F1 + F3) -----
// Đi bộ cây view của màn hình chat bằng ngăn xếp tường minh
// (không đệ quy bằng block — bài học #13) để tìm khung chứa ô
// nhập ở dải đáy: rộng >= 60% bề ngang, sát đáy (đáy cách đáy
// màn <= 80pt, đỉnh không cao hơn 200pt tính từ đáy), cao
// 30..220pt, không phải khung cuộn, và có chứa ô nhập chữ
// (UITextView/UITextField). Ghi log chuỗi lớp của đường chứa
// 3 lần đầu mỗi phiên để đối chiếu trên máy thật.
static int gBarChainLog = 0;
static UIView *ZUSFindInputBar(UIViewController *vc) {
    UIView *root = vc.view;
    if (!root) return nil;
    CGFloat W = root.bounds.size.width, H = root.bounds.size.height;
    if (W <= 0 || H <= 0) return nil;
    UIView *best = nil;
    NSInteger bestDepth = -1;
    CGFloat bestWidth = 0;
    NSMutableArray *stack = [NSMutableArray arrayWithObject:@[root, @0]];
    while (stack.count) {
        NSArray *top = stack.lastObject;
        [stack removeLastObject];
        UIView *cur = top[0];
        NSInteger depth = [top[1] integerValue];
        @try {
            if (cur != root && ![cur isKindOfClass:[UIScrollView class]]) {
                CGRect f = [cur convertRect:cur.bounds toView:root];
                if (f.size.width >= W * 0.6 &&
                    CGRectGetMaxY(f) >= H - 80 && CGRectGetMinY(f) >= H - 200 &&
                    f.size.height >= 30 && f.size.height <= 220) {
                    BOOL hasText = NO;
                    NSMutableArray *inner = [NSMutableArray arrayWithObject:cur];
                    while (inner.count && !hasText) {
                        UIView *iv = inner.lastObject;
                        [inner removeLastObject];
                        if ([iv isKindOfClass:[UITextView class]] || [iv isKindOfClass:[UITextField class]]) { hasText = YES; break; }
                        for (UIView *s in iv.subviews) [inner addObject:s];
                    }
                    if (hasText && (depth > bestDepth || (depth == bestDepth && f.size.width > bestWidth))) {
                        best = cur; bestDepth = depth; bestWidth = f.size.width;
                    }
                }
            }
        } @catch (NSException *e) {}
        for (UIView *s in cur.subviews) [stack addObject:@[s, @(depth + 1)]];
    }
    if (best && gBarChainLog < 3) {
        gBarChainLog++;
        NSMutableArray *chain = [NSMutableArray array];
        UIView *p = best;
        while (p && p != root) { [chain insertObject:NSStringFromClass([p class]) atIndex:0]; p = p.superview; }
        [chain insertObject:NSStringFromClass([root class]) atIndex:0];
        ZUSLog(@"thanh nhập: lần %d — chuỗi lớp: %@", gBarChainLog, [chain componentsJoinedByString:@" > "]);
    }
    return best;
}

// Ô nhập chữ đầu tiên trong thanh (F3).
static UITextView *ZUSFindTextViewIn(UIView *bar) {
    if (!bar) return nil;
    NSMutableArray *stack = [NSMutableArray arrayWithObject:bar];
    while (stack.count) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        if ([cur isKindOfClass:[UITextView class]]) return (UITextView *)cur;
        for (UIView *s in cur.subviews) [stack addObject:s];
    }
    return nil;
}

// Nút gửi trong thanh nhập (F3) — 1.4.31 F3b viết lại bộ
// tìm: bản cũ lấy nút ở rìa phải nhất, bám trúng
// PromoteButton của Zalo (không phải nút gửi) nên nút phủ
// không bao giờ đặt được (log 1.4.30: 0 lần đặt). Nay: ghi
// log dò toàn bộ cây nút trong thanh (3 lần lúc ô nhập
// trống + 3 lần lúc có chữ), loại hẳn lớp PromoteButton,
// ưu tiên nút đang HIỆN khi ô có chữ (phải nhất trong số
// đang hiện), và ghi một lần mỗi phiên đích danh
// targets/actions của nút được chọn để chốt cơ chế bấm.
// 1.4.42: thêm CHUẨN ĐẶT ĐƯỢC vào khâu chọn —
// ứng viên chỉ tính khi không ẩn, alpha >= 0.05
// VÀ đã vào cửa sổ (đúng ba term cổng chặn của
// khâu đặt phủ vẫn đòi). Pháp chứng 1.4.41
// chứng minh nút thắng cũ (TypoButton) là bản
// ma: alpha=0.00, chưa vào cửa sổ, khung ở gốc
// toạ độ — cổng chặn nó là đúng, lỗi nằm ở
// khâu CHỌN vớ phải bản ma. Nay ưu tiên ứng
// viên đặt được (phải nhất); không có thì ngã
// về đúng lựa chọn cũ để log dò còn đối chiếu
// được. Dòng dò nay in cả alpha + có cửa sổ
// của từng ứng viên; dòng "nút gửi được chọn"
// ghi rõ đường thắng (lọc hiện hình / dự
// phòng). Tập lớp ứng viên và hai lớp bị loại
// (PromoteButton, PickerQualityButton) giữ
// nguyên; cổng chặn của khâu đặt phủ giữ
// nguyên.
static int gCDProbeEmptyLog = 0;
static int gCDProbeTextLog = 0;
static BOOL gCDChosenLogged = NO;
static UIButton *ZUSFindSendButtonIn(UIView *bar) {
    if (!bar) return nil;
    UITextView *tv = ZUSFindTextViewIn(bar);
    BOOL hasText = tv.text.length > 0;
    NSMutableArray *buttons = [NSMutableArray array];
    NSMutableArray *stack = [NSMutableArray arrayWithObject:bar];
    while (stack.count) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        if ([cur isKindOfClass:[UIButton class]]) [buttons addObject:cur];
        for (UIView *s in cur.subviews) [stack addObject:s];
    }
    int *budget = hasText ? &gCDProbeTextLog : &gCDProbeEmptyLog;
    if (*budget < 3) {
        (*budget)++;
        NSMutableArray *parts = [NSMutableArray array];
        for (UIButton *b in buttons) {
            CGRect f = CGRectZero;
            @try { f = [b convertRect:b.bounds toView:bar]; } @catch (NSException *e) {}
            [parts addObject:[NSString stringWithFormat:@"%@ %@ ẩn=%d alpha=%.2f cửa sổ=%d icon=%d", NSStringFromClass([b class]), NSStringFromCGRect(f), (int)b.hidden, b.alpha, b.window ? 1 : 0, b.currentImage ? 1 : 0]];
        }
        ZUSLog(@"đếm ngược: dò nút trong thanh nhập lần %d (ô %@, %lu nút): %@", *budget, hasText ? @"có chữ" : @"trống", (unsigned long)buttons.count, [parts componentsJoinedByString:@" | "]);
    }
    UIButton *bestVisible = nil, *bestAny = nil, *bestPlaceable = nil;
    CGFloat bestVisibleX = -1, bestAnyX = -1, bestPlaceableX = -1;
    for (UIButton *b in buttons) {
        // 1.4.40: loại thêm PickerQualityButton (nút
        // chọn chất lượng ảnh, targets KBToolbarView ->
        // toolbarDidPress:) — log 1.4.39: lúc ô có chữ bộ
        // tìm chọn trúng nó làm "nút gửi" rồi khâu đặt
        // phủ kết luận nó chưa hiện, nút phủ không bao
        // giờ đặt được ở đoạn chat chính.
        if ([NSStringFromClass([b class]) isEqualToString:@"PromoteButton"] || [NSStringFromClass([b class]) isEqualToString:@"PickerQualityButton"]) continue;
        CGRect f = CGRectZero;
        @try { f = [b convertRect:b.bounds toView:bar]; } @catch (NSException *e) { continue; }
        CGFloat mx = CGRectGetMaxX(f);
        if (mx > bestAnyX) { bestAnyX = mx; bestAny = b; }
        BOOL visible = !b.hidden && b.alpha >= 0.05;
        if (visible && mx > bestVisibleX) { bestVisibleX = mx; bestVisible = b; }
        // 1.4.42: chuẩn ĐẶT ĐƯỢC = chuẩn hiện
        // cũ CỘNG đã vào cửa sổ (nút chưa vào
        // cửa sổ thì không bấm được — khâu đặt
        // phủ vẫn chặn nó như cũ).
        BOOL placeable = visible && b.window != nil;
        if (placeable && mx > bestPlaceableX) { bestPlaceableX = mx; bestPlaceable = b; }
    }
    // 1.4.42: ưu tiên ứng viên ĐẶT ĐƯỢC phải
    // nhất; không có ứng viên đặt được thì ngã
    // về đúng lựa chọn cũ (không đổi công thức
    // dự phòng — log dò còn đối chiếu được).
    UIButton *chosen = bestPlaceable ? bestPlaceable : ((hasText && bestVisible) ? bestVisible : bestAny);
    BOOL chosenByFilter = (bestPlaceable != nil);
    // 1.4.33 FIX-E: dòng "nút gửi được chọn" chỉ còn ghi ở
    // trạng thái CÓ CHỮ — ô trống không có nút gửi thật,
    // bản 1.4.32 ghi TypoButton (nút chung của thanh công
    // cụ) làm nhiễu kết luận.
    if (chosen && hasText && !gCDChosenLogged) {
        gCDChosenLogged = YES;
        NSMutableArray *desc = [NSMutableArray array];
        for (id t in chosen.allTargets) {
            NSArray *acts = [chosen actionsForTarget:t forControlEvent:UIControlEventTouchUpInside];
            [desc addObject:[NSString stringWithFormat:@"%@ -> %@", NSStringFromClass([t class]), [acts componentsJoinedByString:@","]]];
        }
        ZUSLog(@"đếm ngược: nút gửi được chọn: %@ (%@) — targets/actions khi chạm: %@", NSStringFromClass([chosen class]), chosenByFilter ? @"chọn theo lọc hiện hình" : @"chọn dự phòng (không ứng viên hiện hình)", desc.count ? [desc componentsJoinedByString:@" | "] : @"(không có target nào)");
    }
    return chosen;
}

// 1.4.43: BỘ TÌM NÚT GỬI RIÊNG CHO TRẠNG
// THÁI CÓ CHỮ — dump riêng thanh nhập của
// 1.4.42 (phiên 14:58) chốt nút gửi thật
// của Zalo 26.x: thanh KHÔNG có nút gửi
// riêng, mọi nút dùng chung lớp
// PromoteButton và chung action
// KBToolbarView -> toolbarDidPress: (Zalo
// phân biệt nút bằng chính nút được bấm).
// Lúc có chữ, nút PromoteButton HIỆN HÌNH
// ở rìa PHẢI nhất ({{336,431},{48,48}},
// alpha=1.00) chính là nút mà icon của nó
// biến thành mũi tên gửi; TypoButton chỉ
// có ĐÚNG MỘT bản trong cửa sổ, nằm mép
// trái, alpha=0.00 VĨNH VIỄN — không bao
// giờ là nút gửi. Bộ tìm cũ loại
// PromoteButton (luật từ 1.4.31) nên lúc
// có chữ không còn ứng viên đặt được nào,
// phải ngã về TypoButton tàng hình và bị
// cổng chặn — đó là lý do nút phủ không
// bao giờ đặt được ở đoạn chat chính.
// Hàm này: chỉ loại PickerQualityButton,
// PromoteButton ĐƯỢC dự tuyển; thắng =
// ứng viên ĐẶT ĐƯỢC (không ẩn, alpha >=
// 0.05, đã vào cửa sổ — đúng chuẩn của
// 1.4.42) có TÂM-X TRONG CỬA SỔ lớn
// nhất. Không có ứng viên đặt được thì
// trả nil để lõi đặt phủ ngã về bộ tìm
// cũ nguyên vẹn.
static BOOL gCDRightmostLogged = NO;
static UIButton *ZUSFindSendButtonRightmostPlaceableIn(UIView *bar) {
    if (!bar) return nil;
    NSMutableArray *buttons = [NSMutableArray array];
    NSMutableArray *stack = [NSMutableArray arrayWithObject:bar];
    while (stack.count) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        if ([cur isKindOfClass:[UIButton class]]) [buttons addObject:cur];
        for (UIView *s in cur.subviews) [stack addObject:s];
    }
    UIButton *best = nil;
    CGFloat bestMidX = -1;
    CGRect bestFrame = CGRectZero;
    for (UIButton *b in buttons) {
        if ([NSStringFromClass([b class]) isEqualToString:@"PickerQualityButton"]) continue;
        if (b.hidden || b.alpha < 0.05 || !b.window) continue;
        CGRect wf = CGRectZero;
        @try { wf = [b convertRect:b.bounds toView:nil]; } @catch (NSException *e) { continue; }
        CGFloat mx = CGRectGetMidX(wf);
        if (mx > bestMidX) { bestMidX = mx; best = b; bestFrame = wf; }
    }
    if (best && !gCDRightmostLogged) {
        gCDRightmostLogged = YES;
        NSMutableArray *desc = [NSMutableArray array];
        for (id t in best.allTargets) {
            NSArray *acts = [best actionsForTarget:t forControlEvent:UIControlEventTouchUpInside];
            [desc addObject:[NSString stringWithFormat:@"%@ -> %@", NSStringFromClass([t class]), [acts componentsJoinedByString:@","]]];
        }
        ZUSLog(@"đếm ngược: nút gửi được chọn: %@ (nút hiện hình phải nhất lúc có chữ) — khung trong cửa sổ %@, targets/actions khi chạm: %@", NSStringFromClass([best class]), NSStringFromCGRect(bestFrame), desc.count ? [desc componentsJoinedByString:@" | "] : @"(không có target nào)");
    }
    return best;
}

// ----- F1: khoá gửi nhầm -----
// Đoạn được chỉ định (perChat @"locksend") + công tắc tổng:
// phủ kín ĐÚNG thanh nhập bằng một lớp mờ có nhãn; ấn giữ 2
// giây thì gỡ phủ và mở tạm cho lần vào này; đổi đoạn chat
// là khoá lại (cờ mở tạm chỉ theo mã đoạn + mốc đoạn gần
// nhất, cùng khuôn khoá đoạn chat bằng Face ID).
// 1.4.33 FIX-D: ngân sách log chẩn đoán cổng áp khoá — bản
// 1.4.32 chỉ định đoạn xong mà lớp khoá không hề phủ và
// hàm này thoát im lặng, log không cho biết cổng kẹt ở
// thành phần nào.
static int gSLGateLog = 0;
static BOOL gSLEmptyTidLogged = NO;
static NSTimer *gSLHoldTimer = nil;          // F1 (1.4.35): đồng hồ giữ đủ 2 giây thì mở tạm

static void ZUSSendLockApply(UIViewController *vc) {
    NSString *tid = gZUSCurrentThreadID;
    UIView *bar = ZUSFindInputBar(vc);
    UIView *cover = bar ? [bar viewWithTag:0x5A554C4B] : nil;
    BOOL want = gEnabled && gSendLock && ZUSPerChatBool(tid, @"locksend") &&
                !(gSLUnlockedThread && [gSLUnlockedThread isEqualToString:tid]);
    // 1.4.33 FIX-D: cổng chưa mở thì ghi rõ từng thành
    // phần (tối đa 6 lần/phiên) thay vì thoát im lặng;
    // hành vi gỡ phủ ở dòng dưới giữ nguyên.
    if (!want && gSLGateLog < 6) {
        gSLGateLog++;
        ZUSLog(@"khoá gửi: chưa phủ khoá đoạn %@ — cổng: chính=%d, công tắc tổng khoá gửi=%d, chỉ định đoạn (locksend)=%d, đang mở tạm=%d",
               tid.length ? tid : @"(trống)", (int)gEnabled, (int)gSendLock,
               (int)ZUSPerChatBool(tid, @"locksend"),
               (int)(gSLUnlockedThread && [gSLUnlockedThread isEqualToString:tid]));
    }
    if (!tid.length && !gSLEmptyTidLogged) {
        gSLEmptyTidLogged = YES;
        ZUSLog(@"khoá gửi: chưa rõ mã đoạn chat hiện tại — chưa áp khoá được");
    }
    if (!want) { [cover removeFromSuperview]; return; }
    if (cover) return;
    if (!bar) {
        if (!gSLBarMissLogged) {
            gSLBarMissLogged = YES;
            ZUSLog(@"khoá gửi: chưa tìm thấy thanh nhập của đoạn %@ — tính năng nằm im vòng này", tid);
        }
        return;
    }
    @try {
        // 1.4.35: lớp phủ là UICONTROL — mở tạm bằng THEO
        // DÕI CHẠM trực tiếp (chạm xuống bắt đầu đếm 2
        // giây, nhấc tay là huỷ đếm). Bộ nhận diện ấn giữ
        // UILongPressGestureRecognizer của bản cũ KHÔNG
        // BAO GIỜ kích hoạt được trên máy anh (hai bản
        // liền, 0 dòng "đã mở tạm") nên bỏ hẳn. Lớp mờ
        // chuyển thành view con không nhận chạm, nhãn giữ
        // nguyên — hình ảnh không đổi.
        UIControl *cv = [[UIControl alloc] initWithFrame:bar.bounds];
        cv.tag = 0x5A554C4B;
        cv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        UIVisualEffectView *fx = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];
        fx.frame = cv.bounds;
        fx.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        fx.userInteractionEnabled = NO;
        [cv addSubview:fx];
        UILabel *lab = [[UILabel alloc] initWithFrame:cv.bounds];
        lab.text = @"Đã khoá gửi — ấn giữ 2 giây để mở tạm";
        lab.numberOfLines = 0;
        lab.textAlignment = NSTextAlignmentCenter;
        lab.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
        lab.textColor = [UIColor whiteColor];
        lab.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [cv addSubview:lab];
        [cv addTarget:ZUSFeatureHandlerShared() action:@selector(zus_sendLockTouchDown:) forControlEvents:UIControlEventTouchDown];
        [cv addTarget:ZUSFeatureHandlerShared() action:@selector(zus_sendLockTouchUp:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
        [bar addSubview:cv];
        ZUSLog(@"khoá gửi: đã phủ khoá thanh nhập đoạn %@ (khung thanh %@)", tid, NSStringFromCGRect(bar.frame));
    } @catch (NSException *e) {
        ZUSLog(@"khoá gửi: lỗi phủ khoá: %@", e.name);
    }
}

// ----- F2: làm mờ trong đoạn chat — ĐÃ GỠ ở 1.4.35 -----
// Anh chốt 2026-12-05: "chỉ che mờ ở ngoài thôi". Ba vòng
// liên tiếp đều thua vì phải đánh nhau với cơ chế tái
// dùng ô + tự xếp bố cục của Zalo ngay lúc hiện tin
// (1.4.30 trúng avatar 24x24, 1.4.32 trúng khung chứa cả
// ô, 1.4.34 khung {0,0} kèm giật). Toàn bộ móc hiển thị/
// tái dùng, bộ chọn bong bóng, đường chạm-mở bằng Face
// ID và ghi uid lười của F2 đã gỡ. GIỮ NGUYÊN cho làm
// mờ ở DANH SÁCH (F4 dùng chung): công tắc tổng
// ZUS_KEY_BLUR + hàng trong bảng, sổ uid
// ZUS_KEY_BLURUIDS, cờ @"blurchat" theo đoạn trong kho
// perChat, và các hàm dùng chung (ZUSPerChatBool,
// ZUSVaultUnwrapID / ZUSVaultEntityID, ZUSVaultEntityOfItem).

// ----- F3: gửi đếm ngược -----
// Kho giữ tin khẩn cấp: nội dung tin đang đếm được cất vào
// prefs (khoá cdPending) ngay khi bắt giữ — app có chết giữa
// chừng thì lần mở đoạn đó sau, chữ được trả về ô nhập.
static NSDictionary *ZUSCountdownStash(void) {
    id v = ZUSReadObject(ZUS_KEY_CDPENDING);
    return [v isKindOfClass:[NSDictionary class]] ? v : nil;
}

// Tìm lại nút gửi thật / ô nhập tại thời điểm dùng: ưu tiên
// đối tượng gắn trên nút phủ nếu còn sống trong cửa sổ, ngã
// về dò lại trong màn hình chat hiện tại.
static UIButton *ZUSCountdownResolveButton(UIButton *overlay) {
    UIButton *assoc = overlay ? objc_getAssociatedObject(overlay, &kZUSCDButtonAssoc) : nil;
    if (assoc && assoc.window) return assoc;
    UIViewController *vc = gFeatureChatVC;
    if (vc) {
        UIButton *b = ZUSFindSendButtonIn(ZUSFindInputBar(vc));
        if (b) return b;
    }
    return assoc ?: gCDRealButton;
}

static UITextView *ZUSCountdownResolveTextView(UIButton *overlay) {
    UITextView *assoc = overlay ? objc_getAssociatedObject(overlay, &kZUSCDTextViewAssoc) : nil;
    if (assoc && assoc.window) return assoc;
    if (gCDTextView && gCDTextView.window) return gCDTextView;
    UIViewController *vc = gFeatureChatVC;
    if (vc) {
        UITextView *t = ZUSFindTextViewIn(ZUSFindInputBar(vc));
        if (t) return t;
    }
    return assoc;
}

static void ZUSCountdownExpire(void); // khai báo trước — bộ đếm gọi khi hết giờ

// Đặt nút phủ trong suốt đè đúng nút gửi thật. Chỉ đặt khi
// nút gửi đang HIỆN (Zalo thường chỉ hiện nút gửi khi ô nhập
// đã có chữ — lúc chưa hiện thì chờ thông báo đổi chữ trong
// ô nhập để đặt lại, xem ZUSInstallCountdownObserver).
static int gCDPlaceLog = 0;

// 1.4.39: tìm nút phủ đếm ngược đang hiện — hỏi CẢ
// vc.view LẪN gốc gCDRootView. Từ vòng này nút phủ
// sống trên gốc của thanh nhập (thanh bám theo bàn
// phím, xem ZUSCountdownNoteFired) nên không nhất
// thiết còn nằm trong cây view của màn hình chat;
// mọi chỗ tra "đã đặt phủ chưa" và dọn phủ đều qua
// hàm này để không đặt trùng và dọn không sót.
static UIView *ZUSCountdownFindOverlay(void) {
    UIViewController *vc = gFeatureChatVC;
    if (vc.view) {
        UIView *ov = [vc.view viewWithTag:0x5A554344];
        if (ov) return ov;
    }
    if (gCDRootView) {
        UIView *ov = [gCDRootView viewWithTag:0x5A554344];
        if (ov) return ov;
    }
    return nil;
}

// 1.4.39: LÕI đặt nút phủ từ một cặp (thanh, ô nhập)
// đã chốt — gốc đặt là superview của thanh (dự
// phòng: chính thanh), khung nút phủ quy về gốc đó,
// gốc được ghi vào gCDRootView để các lần tra/dọn
// sau tìm thấy. Thân đặt giữ nguyên từng dòng so
// với bản cũ (vốn đặt trên vc.view).
static void ZUSCountdownPlaceOverlayCore(UIView *bar, UITextView *tv) {
    if (!bar) return;
    UIView *root = bar.superview;
    if (!root) root = bar;
    if (ZUSCountdownFindOverlay()) return;
    if (!tv) tv = ZUSFindTextViewIn(bar);
    // 1.4.43: lúc ô CÓ CHỮ, hỏi bộ tìm
    // phải-nhất-hiện-hình TRƯỚC (nút gửi
    // thật là PromoteButton hiện hình ở
    // rìa phải — xem
    // ZUSFindSendButtonRightmostPlaceableIn);
    // nó không tìm được ứng viên đặt được
    // thì ngã về bộ tìm cũ nguyên vẹn. Ô
    // trống giữ đúng hành vi cũ.
    UIButton *btn = nil;
    if (tv && tv.text.length) btn = ZUSFindSendButtonRightmostPlaceableIn(bar);
    if (!btn) btn = ZUSFindSendButtonIn(bar);
    if (!tv || !btn) return;
    if (btn.hidden || btn.alpha < 0.05 || !btn.window) {
        if (gCDPlaceLog < 3) {
            gCDPlaceLog++;
            ZUSLog(@"đếm ngược: nút gửi (lớp %@) chưa hiện lúc mở đoạn — chờ có chữ trong ô nhập", NSStringFromClass([btn class]));
            // 1.4.41: pháp chứng khâu đặt phủ — log
            // 1.4.40 (phiên 14:12) cho thấy MỌI lần
            // đặt phủ ở đoạn chat chính đều chết ở
            // cổng hiện này với nút TypoButton mà
            // dòng log cũ không nói term nào chặn
            // (ẩn / alpha / chưa vào cửa sổ). Nay
            // ghi rõ term nào trượt kèm trị số +
            // khung quy về cửa sổ, cùng ngân sách
            // log với dòng trên.
            CGRect wf = CGRectZero;
            @try { wf = [btn convertRect:btn.bounds toView:nil]; } @catch (NSException *e) {}
            ZUSLog(@"đếm ngược: nút bị cổng chặn — lớp %@, ẩn=%d, alpha=%.2f, có cửa sổ=%d, khung trong cửa sổ %@",
                   NSStringFromClass([btn class]), (int)btn.hidden, btn.alpha, btn.window ? 1 : 0, NSStringFromCGRect(wf));
        }
        return;
    }
    @try {
        CGRect f = [btn convertRect:btn.bounds toView:root];
        UIButton *ov = [UIButton buttonWithType:UIButtonTypeCustom];
        ov.tag = 0x5A554344;
        ov.frame = f;
        [ov setTitleColor:[UIColor systemRedColor] forState:UIControlStateNormal];
        ov.titleLabel.font = [UIFont boldSystemFontOfSize:16];
        [ov addTarget:ZUSFeatureHandlerShared() action:@selector(zus_countdownTap:) forControlEvents:UIControlEventTouchUpInside];
        objc_setAssociatedObject(ov, &kZUSCDTextViewAssoc, tv, OBJC_ASSOCIATION_ASSIGN);
        objc_setAssociatedObject(ov, &kZUSCDButtonAssoc, btn, OBJC_ASSOCIATION_ASSIGN);
        [root addSubview:ov];
        gCDOverlay = ov; gCDTextView = tv; gCDRealButton = btn;
        gCDRootView = root;
        ZUSLog(@"đếm ngược: đã đặt nút phủ — nút gửi thật %@ (%@), ô nhập %@",
               NSStringFromClass([btn class]), btn.currentImage ? @"có icon" : @"chỉ chữ", NSStringFromClass([tv class]));
    } @catch (NSException *e) {
        ZUSLog(@"đếm ngược: lỗi đặt nút phủ: %@", e.name);
    }
}

// Đường cũ (lúc màn hình chat hiện lên): thanh dò
// từ vc.view bằng ZUSFindInputBar, ô nhập ưu tiên
// ô gõ thật đã cất — nay chỉ còn là bước CHUẨN BỊ
// cặp (thanh, ô) rồi giao cho lõi dùng chung ở
// trên, để sổ sách nút phủ (gốc, tag) là một mối.
static void ZUSCountdownPlaceOverlay(UIViewController *vc) {
    if (!gEnabled || !gSendCountdown) return;
    UIView *root = vc.view;
    if (!root) return;
    if (ZUSCountdownFindOverlay()) return;
    UIView *bar = ZUSFindInputBar(vc);
    // 1.4.38: ưu tiên Ô GÕ THẬT đã qua kiểm chứng
    // "nằm trong đoạn đang mở" ở ZUSCountdownNoteFired
    // (cất ở gCDTextView): thanh dò được mà KHÔNG chứa
    // nó (log 1.4.37: ô trong thanh dò được là ô mồi
    // luôn trống) thì leo cây tổ tiên của chính ô gõ
    // thật tới khung nào có nút gửi để lấy làm thanh.
    UITextView *tv = nil;
    if (gCDTextView && gCDTextView.window && [gCDTextView isDescendantOfView:root]) {
        if (bar && [gCDTextView isDescendantOfView:bar]) {
            tv = gCDTextView;
        } else {
            UIView *anc = gCDTextView.superview;
            while (anc && anc != root) {
                if (ZUSFindSendButtonIn(anc)) { bar = anc; tv = gCDTextView; break; }
                anc = anc.superview;
            }
        }
    }
    ZUSCountdownPlaceOverlayCore(bar, tv);
}

// 1.4.35: bộ kích hoạt đếm ngược xây lại TOÀN CỤC. Bộ
// quan sát "vũ trang theo ô nhập" của FIX-E (1.4.33)
// KHÔNG bắn phát nào trong hai bản liền — anh gõ thật
// mà 0 dòng dò có-chữ (log 1.4.34): ô nhập lúc mở đoạn
// có thể bị Zalo thay mới sau khi vũ trang nên bộ quan
// sát bám theo đối tượng cũ. Nay: MỘT bộ quan sát duy
// nhất cho thông báo đổi chữ của MỌI ô nhập
// (object=nil), lắp một lần ở %ctor; lúc sự kiện nổ
// thì phân giải ô nhập của đoạn chat hiện tại bằng
// đúng bộ máy sẵn có (ZUSCountdownResolveTextView)
// rồi đối chiếu danh tính — không phải ô của đoạn
// đang mở thì bỏ qua. Cổng công tắc giữ nguyên như cũ.
static int gCDFireLog = 0;
static int gCDRawFireLog = 0;
static BOOL gCDTopoLogged = NO;   // 1.4.39: đã ghi chuỗi tổ tiên của ô nhập ở lần nhận đầu tiên hay chưa
static Class gCDChatInputClass = Nil;      // 1.4.40: lớp KBChatInputComponentView — phân giải một lần rồi cache ở đây
static BOOL gCDChatInputClassTried = NO;   // 1.4.40: đã thử phân giải lớp cụm nhập chat hay chưa
static int gCDOutsideClusterLog = 0;       // 1.4.40: ngân sách log bỏ qua ô ngoài cụm nhập chat (tối đa 3/phiên)
static BOOL gCDDumpAppearDone = NO;        // 1.4.41: đã dump cụm nhập ở trạng thái mở đoạn hay chưa
static BOOL gCDDumpTextDone = NO;          // 1.4.41: đã dump cụm nhập ở trạng thái có chữ hay chưa
static BOOL gCDDumpToolbarDone = NO;       // 1.4.42: đã dump thanh nhập + đếm TypoButton ở lần có chữ đầu tiên hay chưa
static Class gCDToolbarClass = Nil;        // 1.4.42: lớp KBToolbarView — phân giải một lần rồi cache ở đây
static BOOL gCDToolbarClassTried = NO;     // 1.4.42: đã thử phân giải lớp KBToolbarView hay chưa
static Class gCDTypoClass = Nil;           // 1.4.42: lớp TypoButton — phân giải một lần rồi cache ở đây
static BOOL gCDTypoClassTried = NO;        // 1.4.42: đã thử phân giải lớp TypoButton hay chưa

// 1.4.41: phân giải lớp cụm nhập chat nếu chưa
// (dùng chung cache với luật nhận ở
// ZUSCountdownNoteFired).
static void ZUSCountdownResolveChatInputClass(void) {
    if (!gCDChatInputClassTried) {
        gCDChatInputClassTried = YES;
        gCDChatInputClass = NSClassFromString(@"KBChatInputComponentView");
    }
}

// 1.4.41: tìm cụm nhập chat bằng cách LEO TỔ
// TIÊN của một view (ô nhập đã nhận, hoặc
// thanh dò được ở đường hiện màn).
static UIView *ZUSCountdownComponentFromView(UIView *v) {
    ZUSCountdownResolveChatInputClass();
    if (!gCDChatInputClass) return nil;
    for (UIView *anc = v; anc; anc = anc.superview) {
        if ([anc isKindOfClass:gCDChatInputClass]) return anc;
    }
    return nil;
}

// 1.4.41: tìm cụm nhập chat bằng cách QUÉT CÂY
// CON của một gốc (ngăn xếp tường minh, không
// đệ quy) — dùng ở đường hiện màn.
static UIView *ZUSCountdownComponentInTree(UIView *root) {
    if (!root) return nil;
    ZUSCountdownResolveChatInputClass();
    if (!gCDChatInputClass) return nil;
    NSMutableArray *stack = [NSMutableArray arrayWithObject:root];
    while (stack.count) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        if ([cur isKindOfClass:gCDChatInputClass]) return cur;
        for (UIView *s in cur.subviews) [stack addObject:s];
    }
    return nil;
}

// 1.4.41: DUMP TOÀN CÂY của cụm nhập chat —
// pháp chứng cho bí ẩn nút gửi: qua mọi vòng
// dò, kho nút UIButton trong thanh chỉ có
// PromoteButton ×4, TypoButton và
// PickerQualityButton thoáng qua — KHÔNG nút
// nào đổi hiện/ẩn theo việc ô có chữ, nên nút
// gửi thật có thể là một UIControl khác hoặc
// một view bắt cử chỉ nằm ở chỗ khác trong
// cụm. Hàm này ghi MỌI view trong cụm (tối đa
// 220), thụt lề theo độ sâu, khung quy về cửa
// sổ; view là UIControl thì kèm
// targets/actions của mọi sự kiện; view có bộ
// nhận diện cử chỉ thì kèm lớp của chúng (để
// nhận diện view gửi chạy bằng cử chỉ). Dòng
// nào có lớp hoặc action chứa "send" (không
// phân biệt hoa thường) được đánh dấu ">>>".
// Cây con được thu vào mảng TRƯỚC (mảng giữ
// tham chiếu an toàn) rồi mới ghi từ mảng.
static void ZUSCountdownDumpComponent(UIView *comp, NSString *state) {
    if (!comp) {
        ZUSLog(@"đếm ngược: dump cụm nhập [%@] — không tìm thấy cụm KBChatInputComponentView", state);
        return;
    }
    NSMutableArray *views = [NSMutableArray array];
    NSMutableArray *depths = [NSMutableArray array];
    NSMutableArray *stack = [NSMutableArray arrayWithObject:comp];
    NSMutableArray *dstack = [NSMutableArray arrayWithObject:@0];
    while (stack.count && views.count < 220) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        NSNumber *dep = dstack.lastObject;
        [dstack removeLastObject];
        [views addObject:cur];
        [depths addObject:dep];
        NSArray *subs = cur.subviews;
        for (NSInteger i = (NSInteger)subs.count - 1; i >= 0; i--) {
            [stack addObject:subs[i]];
            [dstack addObject:@([dep intValue] + 1)];
        }
    }
    ZUSLog(@"đếm ngược: dump cụm nhập [%@] — %lu view (giới hạn 220)", state, (unsigned long)views.count);
    for (NSUInteger idx = 0; idx < views.count; idx++) {
        UIView *v = views[idx];
        int dep = [depths[idx] intValue];
        NSMutableString *indent = [NSMutableString string];
        for (int k = 0; k < dep; k++) [indent appendString:@"  "];
        CGRect wf = CGRectZero;
        @try { wf = [v convertRect:v.bounds toView:nil]; } @catch (NSException *e) {}
        NSString *cls = NSStringFromClass([v class]);
        BOOL mark = ([cls rangeOfString:@"send" options:NSCaseInsensitiveSearch].location != NSNotFound);
        NSMutableString *body = [NSMutableString stringWithFormat:@"%@%@ %@ ẩn=%d alpha=%.2f", indent, cls, NSStringFromCGRect(wf), (int)v.hidden, v.alpha];
        if ([v isKindOfClass:[UIControl class]]) {
            UIControl *ctl = (UIControl *)v;
            NSMutableArray *desc = [NSMutableArray array];
            for (id t in ctl.allTargets) {
                NSArray *acts = [ctl actionsForTarget:t forControlEvent:UIControlEventAllEvents];
                if (!acts) acts = @[];
                for (NSString *a in acts) {
                    if ([a rangeOfString:@"send" options:NSCaseInsensitiveSearch].location != NSNotFound) mark = YES;
                }
                [desc addObject:[NSString stringWithFormat:@"%@ -> %@", NSStringFromClass([t class]), [acts componentsJoinedByString:@","]]];
            }
            if (desc.count) [body appendFormat:@" | targets/actions: %@", [desc componentsJoinedByString:@" ; "]];
        }
        if (v.gestureRecognizers.count) {
            NSMutableArray *grs = [NSMutableArray array];
            for (UIGestureRecognizer *gr in v.gestureRecognizers) [grs addObject:NSStringFromClass([gr class])];
            [body appendFormat:@" | cử chỉ: %@", [grs componentsJoinedByString:@","]];
        }
        NSString *markPrefix = @"";
        if (mark) markPrefix = @">>> ";
        ZUSLog(@"%@đếm ngược: dump cụm nhập [%@] — %@", markPrefix, state, body);
    }
}

// 1.4.42: phân giải lớp KBToolbarView nếu
// chưa (cache dùng cho dump thanh nhập).
static void ZUSCountdownResolveToolbarClass(void) {
    if (!gCDToolbarClassTried) {
        gCDToolbarClassTried = YES;
        gCDToolbarClass = NSClassFromString(@"KBToolbarView");
    }
}

// 1.4.42: phân giải lớp TypoButton nếu chưa
// (cache dùng cho bản đếm TypoButton).
static void ZUSCountdownResolveTypoClass(void) {
    if (!gCDTypoClassTried) {
        gCDTypoClassTried = YES;
        gCDTypoClass = NSClassFromString(@"TypoButton");
    }
}

// 1.4.42: DUMP RIÊNG THANH NHẬP
// (KBToolbarView) ở trạng thái CÓ CHỮ + ĐẾM
// TypoButton TRONG CỬA SỔ. Dump toàn cụm của
// 1.4.41 chết đuối trong cụm con chọn ảnh:
// giới hạn 220 view bị KBContentView + các ô
// chọn ảnh ăn hết nên KHÔNG BAO GIỜ chạm
// được KBToolbarView — đúng phần cần xem
// nhất. Bản này chỉ dump cây của chính thanh
// (tối đa 150 view, thu vào mảng giữ tham
// chiếu trước rồi mới ghi, thụt lề theo độ
// sâu, khung quy về cửa sổ — cùng khuôn bản
// dump cụm), và in targets/actions ĐÚNG
// CÁCH: hỏi RIÊNG từng sự kiện (chạm nhả /
// chạm xuống / đổi trị) thay vì
// UIControlEventAllEvents — bản 1.4.41 hỏi
// gộp mọi sự kiện nên tên action in trống,
// trong khi dòng "nút gửi được chọn" hỏi
// riêng TouchUpInside thì in đúng tên
// selector (đã chứng minh trên máy). Dòng
// nào có lớp hoặc action chứa "send" (không
// phân biệt hoa thường) được đánh dấu ">>>".
// Phần đếm: quét cây con của cửa sổ chứa ô
// nhập (ngăn xếp tường minh, tối đa 400
// view), gom MỌI view thuộc lớp TypoButton —
// pháp chứng 1.4.41 cho thấy nút bị chọn là
// bản ma (alpha=0.00, chưa vào cửa sổ); nếu
// trong cửa sổ còn một TypoButton THẬT đang
// sống thì bản đếm này chốt số lượng kèm
// khung/ẩn/alpha của từng bản (tối đa 6).
static void ZUSCountdownDumpToolbar(UITextView *tv) {
    ZUSCountdownResolveToolbarClass();
    UIView *bar = nil;
    if (gCDToolbarClass) {
        for (UIView *anc = tv.superview; anc; anc = anc.superview) {
            if ([anc isKindOfClass:gCDToolbarClass]) { bar = anc; break; }
        }
    }
    if (!bar) {
        ZUSLog(@"đếm ngược: dump thanh nhập [có chữ] — không tìm thấy thanh KBToolbarView trên chuỗi tổ tiên của ô nhập");
    } else {
        NSMutableArray *views = [NSMutableArray array];
        NSMutableArray *depths = [NSMutableArray array];
        NSMutableArray *stack = [NSMutableArray arrayWithObject:bar];
        NSMutableArray *dstack = [NSMutableArray arrayWithObject:@0];
        while (stack.count && views.count < 150) {
            UIView *cur = stack.lastObject;
            [stack removeLastObject];
            NSNumber *dep = dstack.lastObject;
            [dstack removeLastObject];
            [views addObject:cur];
            [depths addObject:dep];
            NSArray *subs = cur.subviews;
            for (NSInteger i = (NSInteger)subs.count - 1; i >= 0; i--) {
                [stack addObject:subs[i]];
                [dstack addObject:@([dep intValue] + 1)];
            }
        }
        ZUSLog(@"đếm ngược: dump thanh nhập [có chữ] — %lu view (giới hạn 150)", (unsigned long)views.count);
        for (NSUInteger idx = 0; idx < views.count; idx++) {
            UIView *v = views[idx];
            int dep = [depths[idx] intValue];
            NSMutableString *indent = [NSMutableString string];
            for (int k = 0; k < dep; k++) [indent appendString:@"  "];
            CGRect wf = CGRectZero;
            @try { wf = [v convertRect:v.bounds toView:nil]; } @catch (NSException *e) {}
            NSString *cls = NSStringFromClass([v class]);
            BOOL mark = ([cls rangeOfString:@"send" options:NSCaseInsensitiveSearch].location != NSNotFound);
            NSMutableString *body = [NSMutableString stringWithFormat:@"%@%@ %@ ẩn=%d alpha=%.2f", indent, cls, NSStringFromCGRect(wf), (int)v.hidden, v.alpha];
            if ([v isKindOfClass:[UIControl class]]) {
                UIControl *ctl = (UIControl *)v;
                NSMutableArray *desc = [NSMutableArray array];
                UIControlEvents evts[3] = {UIControlEventTouchUpInside, UIControlEventTouchDown, UIControlEventValueChanged};
                for (id t in ctl.allTargets) {
                    for (int ei = 0; ei < 3; ei++) {
                        NSArray *acts = [ctl actionsForTarget:t forControlEvent:evts[ei]];
                        for (NSString *a in acts) {
                            if ([a rangeOfString:@"send" options:NSCaseInsensitiveSearch].location != NSNotFound) mark = YES;
                            [desc addObject:[NSString stringWithFormat:@"%@ -> %@", NSStringFromClass([t class]), a]];
                        }
                    }
                }
                if (desc.count) [body appendFormat:@" | targets/actions: %@", [desc componentsJoinedByString:@" ; "]];
            }
            if (v.gestureRecognizers.count) {
                NSMutableArray *grs = [NSMutableArray array];
                for (UIGestureRecognizer *gr in v.gestureRecognizers) [grs addObject:NSStringFromClass([gr class])];
                [body appendFormat:@" | cử chỉ: %@", [grs componentsJoinedByString:@","]];
            }
            NSString *markPrefix = @"";
            if (mark) markPrefix = @">>> ";
            ZUSLog(@"%@đếm ngược: dump thanh nhập [có chữ] — %@", markPrefix, body);
        }
    }
    // Đếm TypoButton trong cửa sổ của ô nhập.
    ZUSCountdownResolveTypoClass();
    NSMutableArray *typos = [NSMutableArray array];
    UIWindow *win = tv.window;
    if (win && gCDTypoClass) {
        NSMutableArray *wstack = [NSMutableArray arrayWithObject:win];
        NSUInteger walked = 0;
        while (wstack.count && walked < 400) {
            UIView *cur = wstack.lastObject;
            [wstack removeLastObject];
            walked++;
            if ([cur isKindOfClass:gCDTypoClass]) [typos addObject:cur];
            for (UIView *s in cur.subviews) [wstack addObject:s];
        }
    }
    ZUSLog(@"đếm ngược: tổng TypoButton trong cửa sổ = %lu", (unsigned long)typos.count);
    NSUInteger showN = typos.count < 6 ? typos.count : 6;
    for (NSUInteger i = 0; i < showN; i++) {
        UIView *tb = typos[i];
        CGRect wf = CGRectZero;
        @try { wf = [tb convertRect:tb.bounds toView:nil]; } @catch (NSException *e) {}
        ZUSLog(@"đếm ngược: TypoButton #%lu — khung %@ ẩn=%d alpha=%.2f", (unsigned long)(i + 1), NSStringFromCGRect(wf), (int)tb.hidden, tb.alpha);
    }
}
// 1.4.37: đường xử lý CHUNG cho cả hai thông báo đổi
// chữ (UITextView + UITextField). Log 1.4.36: bộ
// quan sát UITextView lắp đủ hai phiên mà 0 dòng bắn
// dù anh gõ thật — chưa phân biệt được do công tắc
// tắt, do ô nhập của Zalo không phải UITextView, hay
// do đối chiếu danh tính rớt im lặng. Nay 6 lần nổ
// ĐẦU TIÊN của cả hai thông báo đều ghi NGUYÊN TRẠNG
// (tên thông báo, lớp của đối tượng, trạng thái cổng,
// có khớp ô nhập của đoạn đang mở hay không) trước
// mọi cổng — lần nổ sau đó mới chạy đường cũ. Đối
// tượng là UITextField: bộ máy đặt nút phủ hiện chỉ
// nhận UITextView (ZUSFindTextViewIn /
// ZUSCountdownResolveTextView đều theo UITextView,
// các hàm bắt giữ/gửi còn lại cũng vậy) — vòng này
// chỉ ghi nhận để dò, chưa luồn qua (ghi rõ ở đây
// thay vì sửa nửa vời vào bộ máy đã chốt).
// 1.4.40: luật 1.4.39 NHẬN NHẦM ô của màn sửa
// Anonymous (log 1.4.39, phiên 13:24:28): ô
// UITextView thường của trình sửa có chuỗi tổ
// tiên qua UINavigationTransitionView /
// UIStackView — KHÔNG qua cụm nhập chat — nhưng
// vẫn lọt lưới vì leo tổ tiên gặp khung chứa
// nút điều hướng _UIModernBarButton; nút phủ bị
// đặt lên nút của màn sửa và đếm ngược chạy
// ngay tại đó (giữ tin, hết giờ bấm "gửi" vào
// nút điều hướng). Nay thêm MỘT điều kiện vào
// chính vòng leo trong thân hàm: chuỗi tổ tiên
// phải chứa một view thuộc lớp
// KBChatInputComponentView (phân giải một lần
// bằng NSClassFromString, cache vào biến tĩnh;
// máy không có lớp này thì coi như không
// khớp). Ô bị loại vì thiếu cụm này được ghi
// log tối đa 3 lần/phiên. Phần còn lại của
// luật nhận + đặt phủ giữ nguyên như 1.4.39.
static void ZUSCountdownNoteFired(NSNotification *note) {
    BOOL gate = gEnabled && gSendCountdown;
    // 1.4.39: LUẬT CHẤP NHẬN KHÔNG NEO — log 1.4.38
    // (phiên duy nhất 12:46) cho thấy CẢ HAI neo của
    // bản trước đều trượt: lúc gõ là bàn phím đang
    // dựng, thanh nhập bị nhấc lên theo bàn phím nên
    // bộ tìm thanh từ vc.view (kiểm tra hình học sát
    // đáy) trả nil — ô phân giải ra trống, dòng "ô
    // mồi" còn không in được; và cụm nhập
    // KBChatInputComponentView / KBToolbarView là
    // cụm BÁM THEO BÀN PHÍM, chuỗi superview của ô
    // nhập không hề đi qua vc.view nên phép "nằm
    // trong đoạn đang mở" cũng hụt — 0 lần nhận, 0
    // lần đặt phủ. Nay bỏ cả hai neo: nhận ô khi
    // cổng mở + đang có đoạn chat mở (mã đoạn khác
    // trống) + đối tượng là UITextView + leo tổ
    // tiên của CHÍNH ô đó gặp một khung mà cây con
    // của nó cho ra nút gửi (ZUSFindSendButtonIn) —
    // khung đó là THANH của ô. Không đụng vc.view,
    // không ZUSFindInputBar, không so địa chỉ nữa.
    UITextView *tv = nil;
    UIView *bar = nil;
    if (gate && gZUSCurrentThreadID.length && [note.object isKindOfClass:[UITextView class]]) {
        UITextView *obj = (UITextView *)note.object;
        // 1.4.40: phân giải lớp cụm nhập chat MỘT
        // LẦN rồi cache; máy không có lớp này thì
        // coi như không khớp (throughComponent
        // luôn NO, ô nào cũng bị loại + ghi log).
        if (!gCDChatInputClassTried) {
            gCDChatInputClassTried = YES;
            gCDChatInputClass = NSClassFromString(@"KBChatInputComponentView");
        }
        BOOL throughComponent = NO;
        for (UIView *anc = obj.superview; anc; anc = anc.superview) {
            if (gCDChatInputClass && [anc isKindOfClass:gCDChatInputClass]) throughComponent = YES;
            if (!bar && ZUSFindSendButtonIn(anc)) bar = anc;
            if (bar && throughComponent) break;
        }
        if (bar && throughComponent) {
            tv = obj;
        } else if (!throughComponent && gCDOutsideClusterLog < 3) {
            // Chuỗi tổ tiên KHÔNG qua cụm nhập chat
            // thật → ô của màn khác (log 1.4.39: ô
            // sửa Anonymous) — bỏ qua, ghi rõ lý do.
            gCDOutsideClusterLog++;
            ZUSLog(@"đếm ngược: bỏ qua ô nhập ngoài cụm nhập chat (không qua KBChatInputComponentView) — lớp ô %@", NSStringFromClass([obj class]));
        }
    }
    BOOL accepted = (tv != nil);
    if (gCDRawFireLog < 6) {
        gCDRawFireLog++;
        ZUSLog(@"đếm ngược: thông báo %@ nổ lần %d — đối tượng lớp %@, cổng (bật=%d, đếm ngược=%d), nhận ô này=%d",
               note.name, gCDRawFireLog, note.object ? NSStringFromClass([note.object class]) : @"(nil)", (int)gEnabled, (int)gSendCountdown, (int)accepted);
    }
    if (!accepted) {
        if ([note.object isKindOfClass:[UITextField class]]) {
            static int gCDFieldLog = 0;
            if (gCDFieldLog < 3) {
                gCDFieldLog++;
                ZUSLog(@"đếm ngược: đối tượng đổi chữ là UITextField (lớp %@) — vòng này chỉ dò, đường đặt nút phủ vẫn theo UITextView", NSStringFromClass([note.object class]));
            }
        }
        return;
    }
    gCDTextView = tv;
    // 1.4.39: một lần mỗi phiên — ghi toàn bộ chuỗi
    // tổ tiên của ô nhập vừa được nhận (từ cửa sổ
    // xuống tới ô) để chốt ô nhập của Zalo sống ở
    // đâu trong cây view.
    if (!gCDTopoLogged) {
        gCDTopoLogged = YES;
        NSMutableArray *chain = [NSMutableArray array];
        for (UIView *sv = tv; sv; sv = sv.superview) [chain insertObject:NSStringFromClass([sv class]) atIndex:0];
        ZUSLog(@"đếm ngược: chuỗi tổ tiên ô nhập — %@", [chain componentsJoinedByString:@" > "]);
    }
    if (ZUSCountdownFindOverlay()) return;
    if (tv.text.length > 0) {
        if (gCDFireLog < 6) {
            gCDFireLog++;
            ZUSLog(@"đếm ngược: ô nhập của đoạn đang mở đổi chữ (có chữ) lần %d — dò cây nút gửi và thử đặt nút phủ", gCDFireLog);
        }
        // 1.4.41: dump cụm nhập một lần mỗi phiên
        // ở trạng thái CÓ CHỮ, ngay trước lần đặt
        // phủ — soi toàn cây cụm tìm nút gửi thật.
        if (!gCDDumpTextDone) {
            gCDDumpTextDone = YES;
            @try {
                UIView *comp = ZUSCountdownComponentFromView(tv);
                ZUSCountdownDumpComponent(comp, @"có chữ");
            } @catch (NSException *e) {
                ZUSLog(@"đếm ngược: lỗi dump cụm nhập (có chữ): %@", e.name);
            }
        }
        // 1.4.42: dump RIÊNG thanh nhập + đếm
        // TypoButton một lần mỗi phiên ở lần
        // có chữ đầu tiên, ngay trước lần đặt
        // phủ — dump toàn cụm của 1.4.41 không
        // chạm được thanh (bị cụm chọn ảnh ăn
        // hết giới hạn), bản này soi đúng cây
        // của thanh và chốt xem còn TypoButton
        // thật nào đang sống trong cửa sổ
        // không.
        if (!gCDDumpToolbarDone) {
            gCDDumpToolbarDone = YES;
            @try {
                ZUSCountdownDumpToolbar(tv);
            } @catch (NSException *e) {
                ZUSLog(@"đếm ngược: lỗi dump thanh nhập (có chữ): %@", e.name);
            }
        }
        ZUSCountdownPlaceOverlayCore(bar, tv);
    }
    // Ô được nhận mà đang trống: chưa đặt phủ. Nhật
    // ký dò nút đã chạy ngay trong lúc leo tổ tiên
    // tìm thanh (bên trong ZUSFindSendButtonIn) nên
    // không cần dò lại ở đây như bản cũ.
}

static void ZUSInstallCountdownObserver(void) {
    if (gCDObserverArmed) return;
    gCDObserverArmed = YES;
    gCDObserverToken = [[NSNotificationCenter defaultCenter] addObserverForName:UITextViewTextDidChangeNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
        ZUSCountdownNoteFired(note);
    }];
    // 1.4.37: nghe thêm kênh đổi chữ của UITextField —
    // nếu ô nhập của Zalo là UITextField thì bản cũ
    // mù hoàn toàn (đúng triệu chứng log 1.4.36).
    gCDObserverTokenF = [[NSNotificationCenter defaultCenter] addObserverForName:UITextFieldTextDidChangeNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
        ZUSCountdownNoteFired(note);
    }];
    ZUSLog(@"đếm ngược: đã lắp bộ quan sát đổi chữ toàn cục (mọi ô nhập, đối chiếu lúc sự kiện nổ)");
}

// Bắt giữ tin: cất kho khẩn cấp, xoá ô nhập, hiện số giây
// ngay trên nút phủ và bắt đầu đếm từng giây.
static void ZUSCountdownStart(UIButton *overlay, UITextView *tv, NSString *text) {
    gCDText = [text copy];
    gCDThread = [gZUSCurrentThreadID copy];
    gCDRemaining = gCDSeconds > 0 ? gCDSeconds : 10;
    gCDOverlay = overlay;
    gCDTextView = tv;
    if (gCDThread.length) ZUSWriteSharedValue(ZUS_KEY_CDPENDING, @{@"thread": gCDThread, @"text": text});
    [tv setText:@""];
    [[NSNotificationCenter defaultCenter] postNotificationName:UITextViewTextDidChangeNotification object:tv];
    [overlay setTitle:[NSString stringWithFormat:@"%d", gCDRemaining] forState:UIControlStateNormal];
    overlay.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.30];
    overlay.layer.cornerRadius = 6;
    // 1.4.31: icon đồng hồ cát trắng đi kèm số giây cho dễ
    // nhận biết đang đếm (khung nút hẹp thì thu chữ xuống
    // 14, giữ icon). Hết giờ/huỷ thì Expire/Cancel xoá sạch
    // cả icon lẫn số — nút gửi gốc của Zalo hiện lại.
    UIImage *hg = [UIImage systemImageNamed:@"hourglass"];
    if (hg) {
        [overlay setImage:[hg imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate] forState:UIControlStateNormal];
        overlay.tintColor = [UIColor whiteColor];
        overlay.titleLabel.font = [UIFont boldSystemFontOfSize:14];
    }
    ZUSLog(@"đếm ngược: giữ tin đoạn %@, %d giây", gCDThread, gCDRemaining);
    gCDTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *t) {
        gCDRemaining--;
        if (gCDRemaining > 0) {
            [gCDOverlay setTitle:[NSString stringWithFormat:@"%d", gCDRemaining] forState:UIControlStateNormal];
        } else {
            [t invalidate];
            if (gCDTimer == t) gCDTimer = nil;
            ZUSCountdownExpire();
        }
    }];
}

// Huỷ đếm: trả nguyên chữ về ô nhập, dọn kho giữ + số trên nút.
static void ZUSCountdownCancel(UIButton *overlay) {
    if (gCDTimer) { [gCDTimer invalidate]; gCDTimer = nil; }
    UITextView *tv = ZUSCountdownResolveTextView(overlay);
    if (tv && gCDText) {
        [tv setText:gCDText];
        [[NSNotificationCenter defaultCenter] postNotificationName:UITextViewTextDidChangeNotification object:tv];
    }
    ZUSWriteSharedValue(ZUS_KEY_CDPENDING, nil);
    gCDText = nil; gCDThread = nil; gCDRemaining = 0;
    [overlay setTitle:nil forState:UIControlStateNormal];
    [overlay setImage:nil forState:UIControlStateNormal];
    overlay.backgroundColor = [UIColor clearColor];
    ZUSLog(@"đếm ngược: đã huỷ, trả chữ về ô nhập");
}

// Hết giờ: trả chữ về ô nhập rồi bấm nút gửi thật ở nhịp
// runloop kế tiếp (để Zalo kịp nhận trạng thái ô nhập mới).
// Không còn với tới được đoạn chat/nút gửi thì GIỮ kho giữ —
// chữ không bao giờ mất im lặng.
static void ZUSCountdownExpire(void) {
    UIButton *overlay = gCDOverlay;
    UITextView *tv = ZUSCountdownResolveTextView(overlay);
    UIButton *btn = ZUSCountdownResolveButton(overlay);
    NSString *text = gCDText;
    if (!tv || !btn || !text.length) {
        ZUSLog(@"đếm ngược: hết giờ nhưng không còn thấy đoạn chat/nút gửi — giữ tin trong kho chờ khôi phục (đoạn %@)", gCDThread);
        [overlay setTitle:nil forState:UIControlStateNormal];
        [overlay setImage:nil forState:UIControlStateNormal];
        overlay.backgroundColor = [UIColor clearColor];
        return;
    }
    [tv setText:text];
    [[NSNotificationCenter defaultCenter] postNotificationName:UITextViewTextDidChangeNotification object:tv];
    NSString *btnClass = NSStringFromClass([btn class]);
    ZUSWriteSharedValue(ZUS_KEY_CDPENDING, nil);
    gCDText = nil; gCDThread = nil;
    [overlay setTitle:nil forState:UIControlStateNormal];
    [overlay setImage:nil forState:UIControlStateNormal];
    overlay.backgroundColor = [UIColor clearColor];
    // 1.4.43: CHỐT CHẶN TRƯỚC KHI BẤM —
    // chữ vừa trả về ô ở trên, kiểm lại
    // LẦN CUỐI ngay trước nhịp bấm: nút
    // gửi thật còn ĐẶT ĐƯỢC (không ẩn,
    // alpha >= 0.05, còn trong cửa sổ —
    // đúng chuẩn hiện hình) VÀ ô nhập
    // hiện còn chữ. Trượt một trong hai
    // thì KHÔNG bấm: chữ đã trả nguyên
    // trong ô cho anh tự xử lý, phần dọn
    // dẹp ở trên đã xong như một lần huỷ
    // (kho giữ đã xoá, số trên nút phủ
    // đã dọn) — tuyệt đối không bấm bừa
    // vào nút có thể đã đổi vai (vd ô
    // trống thì nút phải nhất là nút
    // micro, không phải nút gửi).
    if (btn.hidden || btn.alpha < 0.05 || !btn.window || !tv.text.length) {
        ZUSLog(@"đếm ngược: hết giờ nhưng nút gửi không còn hợp lệ — giữ tin trong ô nhập, không bấm");
        return;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [btn sendActionsForControlEvents:UIControlEventTouchUpInside];
    });
    ZUSLog(@"đếm ngược: hết giờ, đã bấm gửi thật (nút %@)", btnClass);
}

// Mở đoạn chat mà kho giữ còn tin dở của đúng đoạn này: trả
// chữ về ô nhập (chạy cả khi công tắc đã tắt — không để chữ
// nào bị kẹt vì tính năng). Đang đếm thật thì bộ đếm giữ quyền.
static void ZUSCountdownRecoverIfNeeded(UIViewController *vc) {
    if (gCDTimer) return;
    NSDictionary *pend = ZUSCountdownStash();
    if (!pend) return;
    NSString *tid = gZUSCurrentThreadID;
    if (![pend[@"thread"] isEqualToString:tid]) return;
    NSString *text = pend[@"text"];
    UITextView *tv = ZUSFindTextViewIn(ZUSFindInputBar(vc));
    if (tv && text.length) {
        [tv setText:text];
        [[NSNotificationCenter defaultCenter] postNotificationName:UITextViewTextDidChangeNotification object:tv];
        ZUSWriteSharedValue(ZUS_KEY_CDPENDING, nil);
        gCDText = nil; gCDThread = nil;
        ZUSLog(@"đếm ngược: khôi phục tin giữ dở vào ô nhập đoạn %@", tid);
    }
}

// Đổi đoạn giữa chừng khi đang đếm: đoạn cũ còn với tới được
// thì huỷ + trả chữ tại chỗ; không thì dừng đếm và giữ kho
// chờ mở lại đúng đoạn đó.
static void ZUSCountdownThreadChanged(void) {
    if (!gCDTimer) return;
    if (gCDTextView && gCDTextView.window) {
        NSString *oldTid = [gCDThread copy];
        ZUSCountdownCancel(gCDOverlay);
        ZUSLog(@"đếm ngược: đổi đoạn giữa chừng — đã trả chữ về đoạn cũ %@", oldTid);
    } else {
        [gCDTimer invalidate];
        gCDTimer = nil;
        ZUSLog(@"đếm ngược: đổi đoạn giữa chừng, đoạn cũ không còn với tới — giữ tin trong kho chờ mở lại đoạn %@", gCDThread);
    }
}

static void ZUSListOnRowLongPress(UIGestureRecognizer *gr); // khai báo trước (định nghĩa ở khối mờ danh sách 1.4.44 bên dưới) — điểm nổ của quan sát viên ấn giữ dòng
static void ZUSListMenuToggleTapHandler(UIGestureRecognizer *gr); // khai báo trước (định nghĩa ở khối chèn mục menu 1.4.46 bên dưới) — tay chạm của dòng "Làm mờ / Bỏ làm mờ tin nhắn này" do ZUS chèn trong menu ZDSOverlay
static void ZUSListPillTapHandler(UIGestureRecognizer *gr); // khai báo trước (định nghĩa ở khối nút nổi 1.4.48 bên dưới) — tay chạm của nút nổi "Làm mờ / Bỏ làm mờ tin nhắn này"
static void ZUSListPillWatchTick(NSTimer *t); // khai báo trước (định nghĩa ở khối nút nổi 1.4.48 bên dưới) — nhịp canh tự gỡ nút nổi khi menu đóng hoặc có lượt ấn giữ mới
static void ZUSListMenuRowTapHandler(UIGestureRecognizer *gr); // khai báo trước (định nghĩa ở khối menu popup 1.4.49 bên dưới) — tay chạm của dòng "Làm mờ / Bỏ làm mờ tin nhắn này" gắn dưới cùng popup mặc định của Zalo
static void ZUSListServePollTick(NSTimer *t); // khai báo trước (định nghĩa ở khối nút nổi bên dưới) — nhịp canh 0.1 giây của khâu phục vụ menu 1.4.50: popup vừa hiện là gắn dòng ngay

@implementation ZUSFeatureHandler

// F1 (1.4.35): mở tạm bằng theo dõi chạm trực tiếp trên
// lớp phủ UIControl — chạm xuống đếm 2 giây, nhấc tay
// trước hạn là huỷ, đủ 2 giây thì gỡ phủ + mở tạm đoạn
// này cho lần vào hiện tại (đúng hành vi bản cũ định làm
// bằng recognizer nhưng recognizer không bao giờ chạy).
- (void)zus_sendLockTouchDown:(UIControl *)sender {
    if (gSLHoldTimer) { [gSLHoldTimer invalidate]; gSLHoldTimer = nil; }
    ZUSLog(@"khoá gửi: chạm xuống phủ khoá — bắt đầu đếm 2 giây mở tạm");
    gSLHoldTimer = [NSTimer scheduledTimerWithTimeInterval:2.0 target:ZUSFeatureHandlerShared() selector:@selector(zus_sendLockUnlockTimer:) userInfo:sender repeats:NO];
}

- (void)zus_sendLockTouchUp:(UIControl *)sender {
    if (gSLHoldTimer) {
        [gSLHoldTimer invalidate];
        gSLHoldTimer = nil;
        static int uplog = 0;
        if (uplog++ < 6) ZUSLog(@"khoá gửi: nhấc tay trước 2 giây — huỷ đếm mở tạm");
    }
}

- (void)zus_sendLockUnlockTimer:(NSTimer *)t {
    if (gSLHoldTimer == t) gSLHoldTimer = nil;
    UIView *cover = (UIView *)t.userInfo;
    [cover removeFromSuperview];
    if (gZUSCurrentThreadID) gSLUnlockedThread = [gZUSCurrentThreadID copy];
    ZUSLog(@"khoá gửi: đã mở tạm đoạn %@ cho lần vào này (ấn giữ 2 giây)", gZUSCurrentThreadID);
}


// F3: chạm nút phủ. Đang đếm -> huỷ. Chưa đếm: ô nhập trống
// thì chuyển thẳng cho nút gửi thật (giữ nguyên hành vi gốc,
// vd nút micro); có chữ thì bắt giữ và đếm ngược.
- (void)zus_countdownTap:(UIButton *)sender {
    if (gCDTimer) { ZUSCountdownCancel(sender); return; }
    if (!gEnabled || !gSendCountdown) {
        UIButton *b = ZUSCountdownResolveButton(sender);
        [b sendActionsForControlEvents:UIControlEventTouchUpInside];
        return;
    }
    UITextView *tv = ZUSCountdownResolveTextView(sender);
    NSString *text = tv.text ?: @"";
    NSString *trim = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!trim.length) {
        UIButton *b = ZUSCountdownResolveButton(sender);
        [b sendActionsForControlEvents:UIControlEventTouchUpInside];
        return;
    }
    ZUSCountdownStart(sender, tv, text);
}

// 1.4.44: quan sát viên ấn giữ dòng danh sách —
// CHỈ quan sát: chuyển cho hàm pháp chứng hẹn
// dump cửa sổ; tuyệt đối không huỷ, không chặn,
// không sửa cử chỉ gốc của Zalo.
- (void)zus_listLongPressObserved:(UIGestureRecognizer *)gr {
    ZUSListOnRowLongPress(gr);
}

// 1.4.46: chạm vào dòng "Làm mờ / Bỏ làm mờ
// tin nhắn này" do ZUS chèn trong menu
// ZDSOverlay — chuyển cho thân xử lý C (ghi
// chỉ định theo đúng đường bảng, áp ngay
// trên danh sách, đóng menu).
- (void)zus_listMenuToggleTap:(UITapGestureRecognizer *)gr {
    ZUSListMenuToggleTapHandler(gr);
}

// 1.4.48: chạm nút nổi "Làm mờ / Bỏ làm mờ
// tin nhắn này" hiện dưới thẻ ảnh chụp dòng
// khi ấn giữ — chuyển cho thân xử lý C (ghi
// chỉ định theo đúng đường bảng, áp lại
// ngay trên danh sách, đóng menu, gỡ nút).
- (void)zus_listPillTap:(UITapGestureRecognizer *)gr {
    ZUSListPillTapHandler(gr);
}

// 1.4.48: nhịp canh 0.35 giây của nút nổi —
// chuyển cho thân C kiểm tra: menu đã đóng
// hoặc lượt ấn giữ đã đổi thì tự gỡ nút.
- (void)zus_listPillWatch:(NSTimer *)t {
    ZUSListPillWatchTick(t);
}

// 1.4.50: nhịp canh phục vụ menu 0.1 giây —
// chuyển cho thân C: popup mặc định vừa
// hiện là gắn dòng ngay (sửa trễ nhịp của
// lịch cố định +0.35/+0.9 giây ở 1.4.49).
- (void)zus_listServePoll:(NSTimer *)t {
    ZUSListServePollTick(t);
}

// 1.4.49: chạm dòng "Làm mờ / Bỏ làm mờ
// tin nhắn này" do ZUS gắn dưới cùng popup
// mặc định của Zalo — chuyển cho thân xử
// lý C (ghi chỉ định theo đúng đường bảng,
// áp lại ngay trên danh sách, đóng menu).
- (void)zus_listMenuRowTap:(UITapGestureRecognizer *)gr {
    ZUSListMenuRowTapHandler(gr);
}

@end

// Điểm vào duy nhất của cả ba tính năng khi một màn hình chat
// hiện lên — ZUSChatViewWillAppear gọi sau khi đã trích mã
// đoạn chat. Đổi đoạn: trạng thái "mở tạm/mở mờ cho lần vào"
// của đoạn trước bị xoá (khoá/mờ lại), đúng khuôn khoá đoạn
// chat bằng Face ID; quay lại từ bảng ZUS (cùng đoạn) thì
// không bị khoá/mờ lại giữa chừng.
static void ZUSChatFeaturesOnAppear(__unsafe_unretained id self) {
    UIViewController *vc = (UIViewController *)self;
    gFeatureChatVC = vc;
    NSString *tid = gZUSCurrentThreadID;
    if (![tid isEqualToString:gSLLastThread]) {
        if (gSLUnlockedThread && ![gSLUnlockedThread isEqualToString:tid]) gSLUnlockedThread = nil;
        gSLLastThread = [tid copy];
    }
    if (gCDTimer && gCDThread.length && ![gCDThread isEqualToString:tid]) ZUSCountdownThreadChanged();
    ZUSCountdownRecoverIfNeeded(vc);
    @try { ZUSSendLockApply(vc); } @catch (NSException *e) { ZUSLog(@"khoá gửi: lỗi áp khoá: %@", e.name); }
    if (gEnabled && gSendCountdown) {
        @try { ZUSCountdownPlaceOverlay(vc); } @catch (NSException *e) { ZUSLog(@"đếm ngược: lỗi đặt nút phủ: %@", e.name); }
    } else if (!gCDTimer) {
        UIView *ov = ZUSCountdownFindOverlay();
        if (ov) [ov removeFromSuperview];
    }
    // 1.4.41: dump cụm nhập một lần mỗi phiên ở
    // trạng thái MỞ ĐOẠN, ngay sau lần đặt phủ
    // của đường hiện màn — đối chiếu với bản
    // dump lúc có chữ để thấy nút gửi thật xuất
    // hiện khi nào trong cụm. Cụm tìm trong cây
    // của màn hình trước; không thấy thì leo tổ
    // tiên của thanh dò được (cụm bám bàn phím
    // có thể treo NGOÀI cây của màn hình chat).
    if (gEnabled && gSendCountdown && !gCDDumpAppearDone) {
        gCDDumpAppearDone = YES;
        @try {
            UIView *comp = ZUSCountdownComponentInTree(vc.view);
            if (!comp) {
                UIView *barA = ZUSFindInputBar(vc);
                if (barA) comp = ZUSCountdownComponentFromView(barA);
            }
            ZUSCountdownDumpComponent(comp, @"mở đoạn");
        } @catch (NSException *e) {
            ZUSLog(@"đếm ngược: lỗi dump cụm nhập (mở đoạn): %@", e.name);
        }
    }
}

// ----- 1.4.31 F4: làm mờ ở danh sách đoạn chat (tab Tin nhắn) -----
// Theo cùng công tắc tổng "Làm mờ tin nhắn người chỉ định" và
// cùng sổ uid chỉ định (ZUS_KEY_BLURUIDS) như làm mờ trong
// đoạn chat — không có công tắc riêng. Hai pha:
//  (1) DÒ (một lần mỗi phiên, chỉ ghi log): tìm màn hình
//      InboxViewController, bảng của nó và tối đa 8 ô đang
//      hiện — ghi lớp ô, cây view con (2 tầng), selector nào
//      lấy được đối tượng mô hình, uid của mô hình và ĐỘ DÀI
//      tên (không bao giờ ghi nội dung tin xem trước).
//  (2) ÁP (chỉ khi pha dò chứng minh được đường lấy uid):
//      móc layoutSubviews của lớp ô đã dò — ô của người được
//      chỉ định thì phủ mờ đúng nhãn xem trước (tên + avatar
//      giữ rõ như trong đoạn chat), ô khác thì gỡ lớp mờ.
// Lịch thử lại có giới hạn (tối đa 10 lần, hẹn trên hàng chờ
// nền; phần chạm vào UIKit mỗi lần rất nhỏ) — không quét lớp
// trên luồng chính như bài học lag 1.4.21.
static BOOL gListBlurDiscovered = NO;
static BOOL gListBlurHooked = NO;
static BOOL gListBlurStarted = NO;
static int gListBlurDecisionLog = 0;
static int gListBlurSkipLog = 0;
static NSString *gListCellClassName = nil;
static NSArray *gListModelSels = nil;
static NSArray *gListIDSels = nil;
static NSArray *gListNameSels = nil;
static NSString *gListLastChain = nil;   // 1.4.35: chuỗi VC của lần dò gần nhất — in kèm ở dòng kết khi dò hụt
static void ZUSListMenuProbeInboxVC(__unsafe_unretained id vc, __unsafe_unretained id scroll); // khai báo trước (định nghĩa ở khối menu bên dưới) — dò cửa menu của màn hình danh sách, chỉ ghi log

static NSString *ZUSListUidOfModel(__unsafe_unretained id model); // khai báo trước — bộ phân giải bên dưới dùng để chốt đường thắng
static NSMutableArray *gListCellClassNames = nil;  // 1.4.37: mọi lớp ô đã thấy lúc dò — móc layoutSubviews gắn lên tất cả
static NSString *gListLastRoute = nil;             // 1.4.37: đường phân giải thắng gần nhất ("ô.<sel>" / "InboxListItem.<sel>")
static NSString *gListWinRoute = nil;              // 1.4.37: đường thắng đã chốt — thử trước ở mọi lần phân giải sau
static BOOL gListWinLogged = NO;

// 1.4.37: dump TÊN biến/thuộc tính của một lớp (đi
// lên tối đa 4 lớp cha, mỗi danh sách cắt ở 40 tên,
// mỗi lớp chỉ dump một lần mỗi phiên) — vòng săn mô
// hình: log 1.4.36 cho thấy MỌI selector mô hình đã
// biết đều trượt trên cả ba lớp ô, phải nhìn tận nơi
// ô và InboxListItem treo cái gì trong người chúng.
static NSMutableSet *gListDumpedClasses = nil;
static void ZUSListDumpClassMembers(Class cls) {
    if (!cls) return;
    if (!gListDumpedClasses) gListDumpedClasses = [NSMutableSet set];
    NSString *cn = NSStringFromClass(cls);
    if ([gListDumpedClasses containsObject:cn]) return;
    [gListDumpedClasses addObject:cn];
    NSMutableArray *ivars = [NSMutableArray array];
    NSMutableArray *props = [NSMutableArray array];
    Class c = cls;
    for (int depth = 0; c && depth < 4; depth++) {
        unsigned int ic = 0;
        Ivar *il = class_copyIvarList(c, &ic);
        for (unsigned int i = 0; i < ic && ivars.count < 40; i++) {
            const char *nm = ivar_getName(il[i]);
            if (nm) [ivars addObject:@(nm)];
        }
        if (il) free(il);
        unsigned int pc = 0;
        objc_property_t *pl = class_copyPropertyList(c, &pc);
        for (unsigned int i = 0; i < pc && props.count < 40; i++) {
            const char *nm = property_getName(pl[i]);
            if (nm) [props addObject:@(nm)];
        }
        if (pl) free(pl);
        c = class_getSuperclass(c);
    }
    ZUSLog(@"mờ danh sách: dump biến — %@: ivars [%@], props [%@]", cn, [ivars componentsJoinedByString:@", "], [props componentsJoinedByString:@", "]);
}

// 1.4.37: thử một danh sách selector trên một đối
// tượng nguồn — mỗi selector phải qua kiểm tra mã
// hoá (getter trả ĐỐI TƯỢNG, không thêm đối số —
// bài học #54) rồi mới gọi; trúng đối tượng khác
// nil đầu tiên thì dừng và ghi lại đường thắng.
static id ZUSListTrySelectors(__unsafe_unretained id obj, NSArray *sels, NSString *srcName, NSString **routeOut) {
    if (!obj) return nil;
    for (NSString *nm in sels) {
        SEL s = NSSelectorFromString(nm);
        if (![obj respondsToSelector:s]) continue;
        Method m = class_getInstanceMethod([obj class], s);
        const char *enc = m ? method_getTypeEncoding(m) : NULL;
        if (!enc) continue;
        if (enc[0] != '@' && enc[0] != '#') continue;
        if (method_getNumberOfArguments(m) != 2) continue;
        @try {
            id v = ((id (*)(id, SEL))objc_msgSend)(obj, s);
            if (v) {
                if (routeOut) *routeOut = [NSString stringWithFormat:@"%@.%@", srcName, nm];
                return v;
            }
        } @catch (NSException *e) {}
    }
    return nil;
}

// 1.4.37: view InboxListItem trong một ô — log
// 1.4.36 cho thấy mỗi ô chỉ treo đúng một view này
// (390x78) sau một lớp UIView bọc ngoài.
static UIView *ZUSListItemViewOfCell(__unsafe_unretained id cell) {
    if (![cell isKindOfClass:[UIView class]]) return nil;
    for (UIView *s in ((UIView *)cell).subviews) {
        if ([NSStringFromClass([s class]) isEqualToString:@"InboxListItem"]) return s;
        for (UIView *s2 in s.subviews)
            if ([NSStringFromClass([s2 class]) isEqualToString:@"InboxListItem"]) return s2;
    }
    return nil;
}

// 1.4.37: bộ phân giải mô hình DÙNG CHUNG (pha dò
// và đường layout cùng gọi). Bản cũ chỉ hỏi trên
// chính ô bằng 6 selector; nay hỏi cả ô lẫn view
// InboxListItem con, bằng 6 selector cũ cộng thêm
// viewModel / conversation / thread / inboxItem —
// đường nào thắng thì chốt lại, lần sau thử trước,
// và ghi log một lần kèm mã đoạn trích được.
// 1.4.38: cachedItem ĐỨNG ĐẦU danh sách — dump
// biến 1.4.37 cho thấy cả ba lớp ô đều treo sẵn
// biến/thuộc tính tên này mà bộ phân giải chưa
// từng hỏi; trúng thì đường dump lớp + trích mã
// đoạn + chốt đường thắng bên dưới chạy nguyên.
static id ZUSListModelOfCell(__unsafe_unretained id cell) {
    if (!cell) return nil;
    static NSArray *allSels = nil;
    if (!allSels) allSels = @[@"cachedItem", @"inboxEntity", @"entity", @"model", @"item", @"viewModel", @"data", @"conversation", @"thread", @"inboxItem", @"representedObject"];
    NSString *route = nil;
    id v = nil;
    if (gListWinRoute) {
        NSArray *parts = [gListWinRoute componentsSeparatedByString:@"."];
        if (parts.count == 2) {
            id src = [parts[0] isEqualToString:@"InboxListItem"] ? (id)ZUSListItemViewOfCell(cell) : cell;
            v = ZUSListTrySelectors(src, @[parts[1]], parts[0], &route);
        }
    }
    if (!v) v = ZUSListTrySelectors(cell, allSels, @"ô", &route);
    if (!v) {
        UIView *item = ZUSListItemViewOfCell(cell);
        if (item) v = ZUSListTrySelectors(item, allSels, @"InboxListItem", &route);
    }
    if (v && route) {
        gListLastRoute = route;
        if (![route isEqualToString:gListWinRoute]) gListWinRoute = [route copy];
        ZUSListDumpClassMembers([v class]);
        if (!gListWinLogged) {
            NSString *uid = ZUSListUidOfModel(v);
            if (uid.length) {
                gListWinLogged = YES;
                ZUSLog(@"mờ danh sách: mô hình lấy được qua %@ — mã đoạn %@", route, uid);
            }
        }
    }
    return v;
}

// 1.4.39: đọc property 'threadid' của mô hình
// bằng msgSend có kiểm tra mã hoá (bài học #54:
// getter không đối số, trả đối tượng). Log
// 1.4.38: mô hình lấy được qua cachedItem (lớp
// UXInboxMessageCellItem) treo sẵn property
// 'threadid' (dump biến in rõ) nhưng lưới khoá
// của ZUSListUidOfModel hỏi 'threadId' (hoa I)
// nên không với tới — uid ra "(chưa rõ)" ở mọi
// ô. Nhận cả NSString lẫn NSNumber (stringValue).
static NSString *ZUSListThreadIDOfModel(__unsafe_unretained id model) {
    if (!model) return nil;
    SEL s = NSSelectorFromString(@"threadid");
    if (![model respondsToSelector:s]) return nil;
    Method m = class_getInstanceMethod([model class], s);
    const char *enc = m ? method_getTypeEncoding(m) : NULL;
    if (!enc || (enc[0] != '@' && enc[0] != '#')) return nil;
    if (method_getNumberOfArguments(m) != 2) return nil;
    id v = nil;
    @try { v = ((id (*)(id, SEL))objc_msgSend)(model, s); } @catch (NSException *e) {}
    if ([v isKindOfClass:[NSString class]] && [(NSString *)v length]) return (NSString *)v;
    if ([v isKindOfClass:[NSNumber class]]) {
        NSString *sv = [(NSNumber *)v stringValue];
        if (sv.length) return sv;
    }
    return nil;
}

// 1.4.39: lấy đối tượng 'entity' đi cùng mô hình
// (dump biến 1.4.38: UXInboxMessageCellItem có cả
// property 'entity' lẫn ivar '_entity') — getter
// có kiểm tra mã hoá trước, hụt thì đọc thẳng
// ivar _entity khi ivar là object.
static id ZUSListEntityOfModel(__unsafe_unretained id model) {
    if (!model) return nil;
    SEL s = NSSelectorFromString(@"entity");
    if ([model respondsToSelector:s]) {
        Method m = class_getInstanceMethod([model class], s);
        const char *enc = m ? method_getTypeEncoding(m) : NULL;
        if (enc && (enc[0] == '@' || enc[0] == '#') && method_getNumberOfArguments(m) == 2) {
            id v = nil;
            @try { v = ((id (*)(id, SEL))objc_msgSend)(model, s); } @catch (NSException *e) {}
            if (v) return v;
        }
    }
    Ivar iv = class_getInstanceVariable([model class], "_entity");
    if (iv) {
        const char *enc = ivar_getTypeEncoding(iv);
        if (enc && enc[0] == '@') {
            id v = nil;
            @try { v = object_getIvar(model, iv); } @catch (NSException *e) {}
            if (v) return v;
        }
    }
    return nil;
}

static NSString *ZUSListUidOfModel(__unsafe_unretained id model) {
    if (!model || !gListIDSels) return nil;
    for (NSString *k in gListIDSels) {
        id v = nil;
        @try { v = [model valueForKey:k]; } @catch (NSException *e) {}
        NSString *s = ZUSVaultUnwrapID(v);
        if (s.length) return s;
    }
    // 1.4.39: lưới khoá trực tiếp trượt thì ngã về
    // entity đi cùng mô hình — chạy bộ trích mã
    // entity sẵn có (ZUSVaultEntityID) để lấy uid
    // của đoạn 1-1.
    id entity = ZUSListEntityOfModel(model);
    if (entity) {
        NSString *s = ZUSVaultEntityID(entity);
        if (s.length) return s;
    }
    return nil;
}

static NSString *ZUSListNameOfModel(__unsafe_unretained id model) {
    if (!model || !gListNameSels) return nil;
    for (NSString *k in gListNameSels) {
        id v = nil;
        @try { v = [model valueForKey:k]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]] && [v length]) return v;
    }
    return nil;
}

static void ZUSListBlurDiscover(void) {
    if (gListBlurDiscovered) return;
    @try {
        // 1.4.35: DÒ v3 — GHI LẠI TOÀN BỘ CHUỖI VC. Hai
        // vòng trước đều chết ở bước dò mà log chỉ có một
        // dòng "chưa dò xong", không cho biết cây VC thật
        // ra sao: 1.4.32 quét từ gốc cửa sổ khoá, 1.4.33
        // đi qua thanh tab nhưng chỉ nhìn tab đầu tiên và
        // chỉ tìm UITableView. Vòng này: (i) lấy bộ điều
        // khiển tab bằng đúng đường ZUSApplyTabHiding vẫn
        // dùng (quét cửa sổ khoá qua connectedScenes —
        // đường đó đã chứng minh tới được tbc; dự phòng
        // delegate của thanh tab do ZUSFindTabBar tìm);
        // (ii) duyệt MỌI tab, mở gói điều hướng lấy VC
        // trên cùng, GHI lớp của từng VC kèm nó có
        // UITableView hay UICollectionView trong cây
        // view hay không; (iii) ứng viên nào có bảng/bộ
        // sưu tập đang có ô hiện thì dò cấu trúc ô như cũ
        // (cây con, selector mô hình, uid, độ dài tên)
        // rồi bàn giao cho móc layoutSubviews +
        // ZUSListBlurLayout (không đổi một dòng). Chuỗi
        // VC giữ ở gListLastChain để dòng kết "đã thử 10
        // lần" in kèm — log vòng này phải chẩn đoán được.
        UITabBarController *tbc = nil;
        NSString *route = nil;
        {
            UIWindow *win = nil;
            for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
                if (![scene isKindOfClass:[UIWindowScene class]]) continue;
                for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w.isKeyWindow) { win = w; break; }
                if (win) break;
            }
            UIViewController *root = win.rootViewController;
            if ([root isKindOfClass:[UITabBarController class]]) {
                tbc = (UITabBarController *)root;
                route = @"cửa sổ khoá → gốc UITabBarController (đường của ẩn tab)";
            }
        }
        if (!tbc) {
            UIWindow *win = ZUSKeyWindow();
            UITabBar *bar = win ? ZUSFindTabBar(win, nil) : nil;
            id dlg = bar.delegate;
            if ([dlg isKindOfClass:[UITabBarController class]]) {
                tbc = (UITabBarController *)dlg;
                route = @"ZUSFindTabBar → delegate";
            }
        }
        if (!tbc) {
            gListLastChain = @"chưa lấy được UITabBarController";
            ZUSLog(@"mờ danh sách: dò — lần thử này chưa lấy được UITabBarController");
            return;
        }
        NSMutableArray *chainParts = [NSMutableArray array];
        UIViewController *foundVC = nil;
        UIView *foundScroll = nil;
        NSArray *cells = nil;
        for (UIViewController *raw in tbc.viewControllers) {
            UIViewController *vc = raw;
            if ([raw isKindOfClass:[UINavigationController class]]) {
                UINavigationController *nav = (UINavigationController *)raw;
                vc = nav.topViewController ?: nav.viewControllers.firstObject ?: raw;
            }
            UIView *scroll = nil;
            BOOL isTable = NO;
            NSMutableArray *vs = [NSMutableArray arrayWithObject:vc.view];
            while (vs.count && !scroll) {
                UIView *cur = vs.lastObject;
                [vs removeLastObject];
                if ([cur isKindOfClass:[UITableView class]]) { scroll = cur; isTable = YES; break; }
                if ([cur isKindOfClass:[UICollectionView class]]) { scroll = cur; isTable = NO; break; }
                for (UIView *s in cur.subviews) [vs addObject:s];
            }
            [chainParts addObject:[NSString stringWithFormat:@"%@: %@", NSStringFromClass([vc class]), scroll ? (isTable ? @"có UITableView" : @"có UICollectionView") : @"không có bảng/bộ sưu tập"]];
            if (scroll && !foundVC) {
                NSArray *vis = nil;
                if (isTable) vis = [(UITableView *)scroll visibleCells];
                else vis = [(UICollectionView *)scroll visibleCells];
                if (vis.count) { foundVC = vc; foundScroll = scroll; cells = vis; }
            }
        }
        gListLastChain = [chainParts componentsJoinedByString:@" | "];
        ZUSLog(@"mờ danh sách: dò — chuỗi VC qua %@: %@", route ?: @"(không rõ)", gListLastChain);
        if (!foundVC) return;
        gListBlurDiscovered = YES;
        ZUSLog(@"mờ danh sách: tìm thấy %@ với %lu ô đang hiện — bắt đầu dò cấu trúc ô", NSStringFromClass([foundVC class]), (unsigned long)cells.count);
        ZUSLog(@"mờ danh sách: đường dò thành công: %@ — %@ có %lu ô đang hiện", route ?: @"(không rõ)", NSStringFromClass([foundVC class]), (unsigned long)cells.count);
        NSUInteger upto = MIN(cells.count, (NSUInteger)8);
        for (NSUInteger ci = 0; ci < upto; ci++) {
            UIView *cell = cells[ci];
            NSMutableArray *tree = [NSMutableArray array];
            for (UIView *s in cell.subviews) {
                [tree addObject:[NSString stringWithFormat:@"%@ %@", NSStringFromClass([s class]), NSStringFromCGRect(s.frame)]];
                for (UIView *s2 in s.subviews)
                    [tree addObject:[NSString stringWithFormat:@"  %@ %@", NSStringFromClass([s2 class]), NSStringFromCGRect(s2.frame)]];
            }
            ZUSLog(@"mờ danh sách: ô %lu lớp %@ — cây con: %@", (unsigned long)ci, NSStringFromClass([cell class]), [tree componentsJoinedByString:@" | "]);
            // 1.4.37: ghi lại MỌI lớp ô đã thấy (để
            // gắn móc lên tất cả) + dump thành viên
            // của lớp ô và của InboxListItem — vòng
            // săn mô hình cần nhìn tận nơi chúng treo
            // cái gì, vì selector nào cũng đã trượt.
            {
                NSString *ccn = NSStringFromClass([cell class]);
                if (!gListCellClassNames) gListCellClassNames = [NSMutableArray array];
                if (![gListCellClassNames containsObject:ccn]) [gListCellClassNames addObject:ccn];
                ZUSListDumpClassMembers([cell class]);
                UIView *itemView = ZUSListItemViewOfCell(cell);
                if (itemView) ZUSListDumpClassMembers([itemView class]);
            }
            // 1.4.37: phân giải qua bộ phân giải DÙNG
            // CHUNG mới (ô + InboxListItem, 10
            // selector, có kiểm tra mã hoá) thay cho
            // vòng lặp 6 selector tại chỗ của bản cũ.
            id model = ZUSListModelOfCell(cell);
            if (!model) {
                ZUSLog(@"mờ danh sách: ô %lu — không selector mô hình nào trả lời", (unsigned long)ci);
                continue;
            }
            NSString *uid = ZUSListUidOfModel(model);
            NSString *threadid = ZUSListThreadIDOfModel(model);
            NSString *name = ZUSListNameOfModel(model);
            ZUSLog(@"mờ danh sách: ô %lu — mô hình qua '%@' (lớp %@), threadid=%@, uid=%@, tên dài %lu ký tự", (unsigned long)ci, gListLastRoute ?: @"?", NSStringFromClass([model class]), threadid ?: @"(chưa rõ)", uid ?: @"(chưa rõ)", (unsigned long)name.length);
            if ((uid.length || threadid.length) && !gListCellClassName) gListCellClassName = [NSStringFromClass([cell class]) copy];
        }
        // 1.4.35: tiện đường dò luôn cửa menu của chính
        // màn hình danh sách này (chỉ ghi log — khối menu).
        ZUSListMenuProbeInboxVC(foundVC, foundScroll);
        if (gListCellClassName) {
            ZUSLog(@"mờ danh sách: dò xong — lớp ô %@ có đường lấy uid, sẽ lắp móc phủ mờ", gListCellClassName);
        } else {
            ZUSLog(@"mờ danh sách: dò xong — CHƯA ô nào cho uid lúc dò, vẫn lắp móc lên các lớp ô đã thấy và thử phân giải lại ở mỗi lần xếp bố cục");
        }
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: lỗi dò: %@", e.name);
    }
}

// ----- 1.4.44: PHÁP CHỨNG MỜ DANH SÁCH (CHỈ
// ghi log + quan sát — không đổi hành vi áp
// mờ) ----- Ba máy ghi: (A) TAY CẦM — đọc
// targets/actions của _menuGesture (ô) và
// _zdsLongPressedGesture + _zdsPressedGesture
// (InboxListItem) để chỉ mặt đối tượng +
// selector mở menu; (B) DUMP CỬA SỔ SAU ẤN
// GIỮ — gắn quan sát viên thuần vào chính
// _zdsLongPressedGesture của item, một lần ấn
// giữ thật nổ ra thì hẹn dump cây cửa sổ đối
// chiếu nền mở phiên để menu tuỳ biến tự sáng
// lên; (C) QUYẾT ĐỊNH TỪNG Ô — ghi đúng các
// đầu vào quyết định mờ thật sự tra kèm kết
// luận, chốt điểm gãy giữa chỉ định và vẽ.
static NSMutableSet *gListGestureDone = nil;      // lớp ô đã đọc tay cầm (một lần/lớp/phiên)
static NSMutableSet *gListObservedGestures = nil; // cử chỉ đã gắn quan sát viên (khử trùng theo chính cử chỉ)
static BOOL gListAttachLogged = NO;
static BOOL gListAttachFailLogged = NO;
static NSSet *gListBaselineTopClasses = nil;     // lớp các view tầng 1 của cửa sổ lúc mở phiên
static BOOL gListBaselineTaken = NO;
static BOOL gListMenuDumpArmed = NO;             // đã hẹn dump sau ấn giữ hay chưa (một lần/phiên)
static NSMutableSet *gListDecisionSeenSet = nil; // threadid đã ghi quyết định
static int gListDecisionCount = 0;               // số dòng quyết định đã ghi (tối đa 12/phiên)

// Đọc một biến đối tượng chứa cử chỉ theo tên
// (đúng khuôn đọc ivar _entity của bộ phân
// giải: kiểm tra mã hoá '@' trước,
// object_getIvar trong @try).
static UIGestureRecognizer *ZUSListGestureIvar(__unsafe_unretained id obj, const char *name) {
    if (!obj || !name) return nil;
    Ivar iv = class_getInstanceVariable([obj class], name);
    if (!iv) return nil;
    const char *enc = ivar_getTypeEncoding(iv);
    if (!enc || enc[0] != '@') return nil;
    id v = nil;
    @try { v = object_getIvar(obj, iv); } @catch (NSException *e) {}
    return [v isKindOfClass:[UIGestureRecognizer class]] ? (UIGestureRecognizer *)v : nil;
}

// Bóc một phần tử của mảng 'targets' của cử
// chỉ: phần tử là đối tượng bọc riêng của
// UIKit giữ _target + _action. Thử KVC trước,
// hụt thì đọc thẳng ivar (action đọc theo
// khuôn con trỏ của ZUSRewriteBoolIvar). Mọi
// bước đều trong @try — bóc không được thì
// trả NO, nơi gọi tự ghi rõ.
static BOOL ZUSListWrapperTargetAction(__unsafe_unretained id w, id *targetOut, SEL *actionOut) {
    if (targetOut) *targetOut = nil;
    if (actionOut) *actionOut = NULL;
    if (!w) return NO;
    id tgt = nil;
    @try { tgt = [w valueForKey:@"target"]; } @catch (NSException *e) {}
    if (!tgt) {
        Ivar iv = class_getInstanceVariable([w class], "_target");
        if (iv) {
            const char *enc = ivar_getTypeEncoding(iv);
            if (enc && enc[0] == '@') { @try { tgt = object_getIvar(w, iv); } @catch (NSException *e) {} }
        }
    }
    SEL act = NULL;
    Ivar av = class_getInstanceVariable([w class], "_action");
    if (av) {
        @try { act = *(SEL *)((char *)(__bridge void *)w + ivar_getOffset(av)); } @catch (NSException *e) {}
    }
    if (!act) {
        @try {
            id a2 = [w valueForKey:@"action"];
            if ([a2 isKindOfClass:[NSString class]]) act = NSSelectorFromString((NSString *)a2);
        } @catch (NSException *e) {}
    }
    if (targetOut) *targetOut = tgt;
    if (actionOut) *actionOut = act;
    return (tgt != nil || act != NULL);
}

// Mô tả targets/actions của một cử chỉ thành
// "LớpTarget -> selector ; ..." — cử chỉ
// trống hay đọc không được thì nói rõ thay
// vì im lặng.
static NSString *ZUSListGestureDesc(UIGestureRecognizer *gr) {
    if (!gr) return @"(không có cử chỉ)";
    NSArray *targets = nil;
    @try { targets = [gr valueForKey:@"targets"]; } @catch (NSException *e) {}
    if (![targets isKindOfClass:[NSArray class]]) return @"(không đọc được targets)";
    if (!targets.count) return @"(cử chỉ chưa có target nào)";
    NSMutableArray *parts = [NSMutableArray array];
    for (id w in targets) {
        id tgt = nil;
        SEL act = NULL;
        ZUSListWrapperTargetAction(w, &tgt, &act);
        [parts addObject:[NSString stringWithFormat:@"%@ -> %@", tgt ? NSStringFromClass([tgt class]) : @"(không rõ target)", act ? NSStringFromSelector(act) : @"(không rõ action)"]];
    }
    return [parts componentsJoinedByString:@" ; "];
}

// Cử chỉ đã có sẵn cặp (handler, selector)
// này trong targets của chính nó chưa —
// đường khử trùng chính của khâu gắn quan
// sát viên.
static BOOL ZUSListGestureHasTarget(UIGestureRecognizer *gr, __unsafe_unretained id handler, SEL sel) {
    if (!gr || !handler || !sel) return NO;
    NSArray *targets = nil;
    @try { targets = [gr valueForKey:@"targets"]; } @catch (NSException *e) {}
    if (![targets isKindOfClass:[NSArray class]]) return NO;
    for (id w in targets) {
        id tgt = nil;
        SEL act = NULL;
        ZUSListWrapperTargetAction(w, &tgt, &act);
        if (tgt == handler && act == sel) return YES;
    }
    return NO;
}

// (A) TAY CẦM: mỗi lớp ô một lần mỗi phiên —
// đọc _menuGesture của ô và
// _zdsLongPressedGesture + _zdsPressedGesture
// của InboxListItem con, ghi từng cặp
// target/action. Ô chưa có InboxListItem
// thì chờ lần xếp bố cục sau (chưa đánh dấu
// xong).
static void ZUSListGestureIntrospect(__unsafe_unretained id cell) {
    if (!cell) return;
    if (!gListGestureDone) gListGestureDone = [NSMutableSet set];
    NSString *cn = NSStringFromClass([cell class]);
    if ([gListGestureDone containsObject:cn]) return;
    UIView *item = ZUSListItemViewOfCell(cell);
    if (!item) return;
    [gListGestureDone addObject:cn];
    @try {
        UIGestureRecognizer *mg = ZUSListGestureIvar(cell, "_menuGesture");
        UIGestureRecognizer *lg = ZUSListGestureIvar(item, "_zdsLongPressedGesture");
        UIGestureRecognizer *pg = ZUSListGestureIvar(item, "_zdsPressedGesture");
        ZUSLog(@"mờ danh sách: tay cầm — ô %@ menuGesture → %@", cn, ZUSListGestureDesc(mg));
        ZUSLog(@"mờ danh sách: tay cầm — ô %@ item longPress → %@", cn, ZUSListGestureDesc(lg));
        ZUSLog(@"mờ danh sách: tay cầm — ô %@ item press → %@", cn, ZUSListGestureDesc(pg));
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: tay cầm — ô %@ đọc cử chỉ lỗi (%@)", cn, e.name);
    }
}

// (B1) NỀN CỬA SỔ: ở lần xếp bố cục đầu
// tiên của phiên mà ô đã thuộc một cửa sổ,
// chụp lớp của mọi view tầng 1 của cửa sổ
// đó — bản dump sau ấn giữ đối chiếu với
// nền này để nhánh tầng 1 nào lạ (menu tuỳ
// biến) tự sáng lên.
static void ZUSListBaselineCapture(__unsafe_unretained id cell) {
    if (gListBaselineTaken) return;
    if (![cell isKindOfClass:[UIView class]]) return;
    UIWindow *win = ((UIView *)cell).window;
    if (!win) return;
    gListBaselineTaken = YES;
    NSMutableSet *tops = [NSMutableSet set];
    for (UIView *s in win.subviews) [tops addObject:NSStringFromClass([s class])];
    gListBaselineTopClasses = tops;
    ZUSLog(@"mờ danh sách: nền cửa sổ — lớp các view tầng 1 lúc mở phiên: %@", [[tops allObjects] componentsJoinedByString:@", "]);
}

// (B2) DUMP CỬA SỔ SAU ẤN GIỮ: cây con của
// cửa sổ chứa danh sách, sâu tối đa 4 tầng
// từ gốc cửa sổ, tối đa 200 view — thu vào
// mảng giữ tham chiếu trước rồi mới ghi
// (cùng khuôn dump của đếm ngược: thụt lề
// theo độ sâu, khung quy về cửa sổ, ẩn,
// alpha, hậu tố cử chỉ). Mọi dòng thuộc
// nhánh tầng 1 mà lớp của view gốc nhánh
// KHÔNG nằm trong nền mở phiên thì mang
// tiền tố ">>>".
static void ZUSListDumpWindowAfterLongPress(UIWindow *win) {
    if (!win) {
        ZUSLog(@"mờ danh sách: dump cửa sổ sau ấn giữ dòng — không có cửa sổ");
        return;
    }
    NSMutableArray *views = [NSMutableArray array];
    NSMutableArray *depths = [NSMutableArray array];
    NSMutableArray *branches = [NSMutableArray array];
    NSMutableArray *stack = [NSMutableArray arrayWithObject:win];
    NSMutableArray *dstack = [NSMutableArray arrayWithObject:@0];
    NSMutableArray *bstack = [NSMutableArray arrayWithObject:@""];
    while (stack.count && views.count < 200) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        NSNumber *dep = dstack.lastObject;
        [dstack removeLastObject];
        NSString *br = bstack.lastObject;
        [bstack removeLastObject];
        [views addObject:cur];
        [depths addObject:dep];
        [branches addObject:br];
        if ([dep intValue] >= 4) continue;
        NSArray *subs = cur.subviews;
        for (NSInteger i = (NSInteger)subs.count - 1; i >= 0; i--) {
            UIView *s = subs[i];
            [stack addObject:s];
            [dstack addObject:@([dep intValue] + 1)];
            [bstack addObject:([dep intValue] == 0 ? NSStringFromClass([s class]) : br)];
        }
    }
    ZUSLog(@"mờ danh sách: dump cửa sổ sau ấn giữ dòng — %lu view (sâu tối đa 4, giới hạn 200)", (unsigned long)views.count);
    for (NSUInteger idx = 0; idx < views.count; idx++) {
        UIView *v = views[idx];
        int dep = [depths[idx] intValue];
        NSMutableString *indent = [NSMutableString string];
        for (int k = 0; k < dep; k++) [indent appendString:@"  "];
        CGRect wf = CGRectZero;
        @try { wf = [v convertRect:v.bounds toView:nil]; } @catch (NSException *e) {}
        NSMutableString *body = [NSMutableString stringWithFormat:@"%@%@ %@ ẩn=%d alpha=%.2f", indent, NSStringFromClass([v class]), NSStringFromCGRect(wf), (int)v.hidden, v.alpha];
        if (v.gestureRecognizers.count) {
            NSMutableArray *grs = [NSMutableArray array];
            for (UIGestureRecognizer *g in v.gestureRecognizers) [grs addObject:NSStringFromClass([g class])];
            [body appendFormat:@" | cử chỉ: %@", [grs componentsJoinedByString:@","]];
        }
        NSString *br = branches[idx];
        BOOL mark = (br.length && gListBaselineTopClasses && ![gListBaselineTopClasses containsObject:br]);
        ZUSLog(@"%@mờ danh sách: dump cửa sổ sau ấn giữ dòng — %@", mark ? @">>> " : @"", body);
    }
}

// (B4) 1.4.45: DUMP TRỌN CÂY ZDSOverlay —
// cùng điểm nổ với bản dump cửa sổ nông
// (B2): hẹn thêm ở +1.2 giây, tìm
// ZDSOverlay trong các view tầng 1 của
// cửa sổ (lớp tra một lần bằng
// NSClassFromString, lấy bản thêm SAU
// CÙNG; không thấy thì ghi rõ) rồi dump
// TOÀN BỘ cây con của nó — không giới
// hạn độ sâu, tối đa 300 view, ngăn xếp
// tường minh, thu vào mảng giữ tham
// chiếu trước rồi mới ghi, cùng khuôn
// dump thanh nhập của đếm ngược (thụt
// lề theo độ sâu, khung quy về cửa sổ,
// ẩn, alpha, hậu tố cử chỉ,
// targets/actions hỏi RIÊNG từng sự
// kiện); riêng lá UILabel/UIButtonLabel
// thì kèm chữ đang hiện khi ngắn để đọc
// được tên các mục menu.
static Class gListZDSOverlayClass = Nil;
static void ZUSListPillShowAttempt(void); // khai báo trước (định nghĩa ở khối nút nổi 1.4.48 bên dưới) — khâu bắt ô hẹn hiện nút nổi "Làm mờ / Bỏ làm mờ tin nhắn này" vào hàm này (bản 1.4.46/1.4.47 hẹn hàm chèn mục vào ZDSOverlay, đã bỏ)
static void ZUSListMenuCaptureFromCell(__unsafe_unretained id cell, NSString *srcLabel); // khai báo trước (định nghĩa ở khối chèn mục menu bên dưới) — 1.4.47: khâu bắt ô cho hàm chèn, điểm nổ quan sát viên ấn giữ ở ngay dưới gọi
static void ZUSListDumpZDSOverlay(UIWindow *win) {
    if (!win) {
        ZUSLog(@"mờ danh sách: dump ZDSOverlay — không có cửa sổ");
        return;
    }
    if (!gListZDSOverlayClass) gListZDSOverlayClass = NSClassFromString(@"ZDSOverlay");
    UIView *overlay = nil;
    if (gListZDSOverlayClass) {
        for (UIView *s in win.subviews) if ([s isKindOfClass:gListZDSOverlayClass]) overlay = s;
    }
    if (!overlay) {
        ZUSLog(@"mờ danh sách: dump ZDSOverlay — không thấy ZDSOverlay nào trên cửa sổ lúc +1.2 giây");
        return;
    }
    NSMutableArray *views = [NSMutableArray array];
    NSMutableArray *depths = [NSMutableArray array];
    NSMutableArray *stack = [NSMutableArray arrayWithObject:overlay];
    NSMutableArray *dstack = [NSMutableArray arrayWithObject:@0];
    while (stack.count && views.count < 300) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        NSNumber *dep = dstack.lastObject;
        [dstack removeLastObject];
        [views addObject:cur];
        [depths addObject:dep];
        NSArray *subs = cur.subviews;
        for (NSInteger i = (NSInteger)subs.count - 1; i >= 0; i--) {
            [stack addObject:subs[i]];
            [dstack addObject:@([dep intValue] + 1)];
        }
    }
    ZUSLog(@"mờ danh sách: dump ZDSOverlay — %lu view (giới hạn 300)", (unsigned long)views.count);
    for (NSUInteger idx = 0; idx < views.count; idx++) {
        UIView *v = views[idx];
        int dep = [depths[idx] intValue];
        NSMutableString *indent = [NSMutableString string];
        for (int k = 0; k < dep; k++) [indent appendString:@"  "];
        CGRect wf = CGRectZero;
        @try { wf = [v convertRect:v.bounds toView:nil]; } @catch (NSException *e) {}
        NSMutableString *body = [NSMutableString stringWithFormat:@"%@%@ %@ ẩn=%d alpha=%.2f", indent, NSStringFromClass([v class]), NSStringFromCGRect(wf), (int)v.hidden, v.alpha];
        if ([v isKindOfClass:[UIControl class]]) {
            UIControl *ctl = (UIControl *)v;
            NSMutableArray *desc = [NSMutableArray array];
            UIControlEvents evts[3] = {UIControlEventTouchUpInside, UIControlEventTouchDown, UIControlEventValueChanged};
            for (id t in ctl.allTargets) {
                for (int ei = 0; ei < 3; ei++) {
                    NSArray *acts = [ctl actionsForTarget:t forControlEvent:evts[ei]];
                    for (NSString *a in acts) [desc addObject:[NSString stringWithFormat:@"%@ -> %@", NSStringFromClass([t class]), a]];
                }
            }
            if (desc.count) [body appendFormat:@" | targets/actions: %@", [desc componentsJoinedByString:@" ; "]];
        }
        if (v.gestureRecognizers.count) {
            NSMutableArray *grs = [NSMutableArray array];
            for (UIGestureRecognizer *g in v.gestureRecognizers) [grs addObject:NSStringFromClass([g class])];
            [body appendFormat:@" | cử chỉ: %@", [grs componentsJoinedByString:@","]];
        }
        if ([v isKindOfClass:[UILabel class]]) {
            NSString *t = ((UILabel *)v).text;
            if (t.length && t.length <= 40) [body appendFormat:@" chữ='%@'", t];
        }
        ZUSLog(@"mờ danh sách: dump ZDSOverlay — %@", body);
    }
}

// (B3) ĐIỂM NỔ CỦA QUAN SÁT VIÊN: một lần
// ấn giữ dòng BẮT ĐẦU (trạng thái Began)
// thì hẹn đúng MỘT bản dump sau 0.8 giây
// trên hàng chờ chính — đủ lâu để menu
// tuỳ biến của Zalo kịp dựng xong. Quan
// sát viên không bao giờ huỷ, chặn hay
// sửa cử chỉ gốc.
static void ZUSListOnRowLongPress(UIGestureRecognizer *gr) {
    if (!gr || gr.state != UIGestureRecognizerStateBegan) return;
    // 1.4.47: BẮT Ô NGAY TẠI ĐIỂM NỔ — leo từ
    // view của chính cử chỉ (cử chỉ gắn trên
    // InboxListItem) lên các view tổ tiên tới
    // khi gặp một trong ba lớp ô danh sách,
    // rồi điền ngữ cảnh cho hàm chèn. Khâu
    // này chạy ở MỌI lần ấn giữ (không bị
    // cổng "dump một lần/phiên" ở dưới chặn)
    // vì mỗi lần ấn giữ là một ô khác nhau.
    @try {
        UIView *cellHit = nil;
        for (UIView *p = gr.view; p; p = p.superview) {
            BOOL isCell = NO;
            for (NSString *cn in @[@"UXInboxMessageCell", @"UXInboxAvatarGroupMessageCell", @"UXInboxZinstantCell"]) {
                Class c = NSClassFromString(cn);
                if (c && [p isKindOfClass:c]) { isCell = YES; break; }
            }
            if (isCell) { cellHit = p; break; }
        }
        if (cellHit) ZUSListMenuCaptureFromCell(cellHit, @"quan sát viên ấn giữ (view của cử chỉ)");
        else ZUSLog(@"mờ danh sách: chèn mục menu — quan sát viên nổ nhưng leo từ view của cử chỉ (%@) không gặp ô danh sách nào", gr.view ? NSStringFromClass([gr.view class]) : @"(không rõ)");
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: chèn mục menu — bắt ô qua quan sát viên lỗi (%@)", e.name);
    }
    if (gListMenuDumpArmed) return;
    gListMenuDumpArmed = YES;
    UIWindow *win = gr.view.window;
    ZUSLog(@"mờ danh sách: bắt được ấn giữ dòng (cử chỉ gắn trên %@) — hẹn dump cửa sổ sau 0.8 giây", gr.view ? NSStringFromClass([gr.view class]) : @"(không rõ view)");
    if (!win) {
        ZUSLog(@"mờ danh sách: dump cửa sổ sau ấn giữ dòng — view của cử chỉ chưa thuộc cửa sổ nào, bỏ qua");
        return;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        ZUSListDumpWindowAfterLongPress(win);
    });
    // 1.4.45: hẹn thêm dump TRỌN cây ZDSOverlay ở +1.2
    // giây — các mục menu thật của Zalo cần thêm thời
    // gian dựng so với bản dump cửa sổ nông ở +0.8 giây.
    ZUSLog(@"mờ danh sách: hẹn thêm dump ZDSOverlay sau 1.2 giây");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        ZUSListDumpZDSOverlay(win);
    });
    // 1.4.48: lịch hiện nút nổi +0.35/+0.9
    // giây nay nằm ngay trong khâu bắt ô
    // (ZUSListMenuCaptureFromCell, gọi ở
    // trên) — bản 1.4.46/1.4.47 còn hẹn thêm
    // hàm chèn ở đây làm đường dự phòng, đã
    // bỏ cùng khâu chèn.
}

// (B4) GẮN QUAN SÁT VIÊN: thêm handler
// dùng chung của ZUSFeatureHandler làm
// target PHỤ trên chính
// _zdsLongPressedGesture của item — cử
// chỉ gốc giữ nguyên mọi target sẵn có,
// quan sát viên chỉ nghe ké. Khử trùng
// hai lớp: soi targets sẵn có của cử chỉ
// (đường chính) + sổ các cử chỉ đã gắn
// của phiên.
static void ZUSListLongPressObserverAttach(__unsafe_unretained id cell) {
    UIView *item = ZUSListItemViewOfCell(cell);
    if (!item) return;
    UIGestureRecognizer *lg = ZUSListGestureIvar(item, "_zdsLongPressedGesture");
    if (!lg) return;
    if (!gListObservedGestures) gListObservedGestures = [NSMutableSet set];
    if ([gListObservedGestures containsObject:lg]) return;
    [gListObservedGestures addObject:lg];
    @try {
        id handler = ZUSFeatureHandlerShared();
        SEL sel = @selector(zus_listLongPressObserved:);
        if (ZUSListGestureHasTarget(lg, handler, sel)) {
            if (!gListAttachLogged) {
                gListAttachLogged = YES;
                ZUSLog(@"mờ danh sách: quan sát viên ấn giữ đã có sẵn trên _zdsLongPressedGesture — không gắn trùng");
            }
            return;
        }
        [lg addTarget:handler action:sel];
        if (!gListAttachLogged) {
            gListAttachLogged = YES;
            ZUSLog(@"mờ danh sách: đã gắn quan sát viên vào _zdsLongPressedGesture của InboxListItem — chờ anh ấn giữ một dòng");
        }
    } @catch (NSException *e) {
        if (!gListAttachFailLogged) {
            gListAttachFailLogged = YES;
            ZUSLog(@"mờ danh sách: gắn quan sát viên ấn giữ thất bại (%@)", e.name);
        }
    }
}

// (C) QUYẾT ĐỊNH TỪNG Ô: ghi đúng các đầu
// vào mà điểm quyết định mờ thật sự tra —
// threadid có trong kho blurchat theo đoạn
// không, uid có trong sổ uid không, công
// tắc mờ tổng — kèm kết luận. Mỗi
// threadid một lần, tối đa 12 dòng/phiên
// (ô không trích được mã thì dùng khoá
// gộp, tối đa một dòng).
static void ZUSListLogDecision(NSString *threadid, NSString *uid, BOOL inGroupStore, BOOL inUidBook, NSString *verdict) {
    NSString *qdKey = threadid.length ? threadid : (uid.length ? uid : @"(không mã)");
    if (!gListDecisionSeenSet) gListDecisionSeenSet = [NSMutableSet set];
    if ([gListDecisionSeenSet containsObject:qdKey] || gListDecisionCount >= 12) return;
    [gListDecisionSeenSet addObject:qdKey];
    gListDecisionCount++;
    ZUSLog(@"mờ danh sách: quyết định ô — threadid=%@, trong kho nhóm=%d, uid=%@, trong sổ uid=%d, công tắc mờ tổng=%d, kết luận=%@",
           threadid.length ? threadid : @"(chưa rõ)", (int)inGroupStore,
           uid.length ? uid : @"(chưa rõ)", (int)inUidBook,
           (int)(gEnabled && gBlurPrivate), verdict);
}

// ----- 1.4.45: PHÁP CHỨNG MỜ DANH SÁCH VÒNG 2
// (CHỈ ghi log + quan sát — không đổi hành vi
// áp mờ, không đổi khâu nhận ô) ----- (A) MÓC
// LOG-ONLY _handleMenuGesture:: pháp chứng
// 1.4.44 chỉ mặt tay cầm mở menu là method
// _handleMenuGesture: của CHÍNH lớp ô. Móc
// được lắp bằng MSHookMessageEx tại cùng
// điểm lắp móc layout của danh sách, theo
// ĐÚNG khuôn kiểm tra hình dạng của các cửa
// đã chứng minh: đọc mã hoá của method
// trước, CHỈ gắn khi đạt khuôn, thân móc
// gọi orig nguyên vẹn rồi mới ghi log.
// Khuôn được chấp nhận (họ v@:@): trả void,
// tổng 3 tham số kể cả self/_cmd — tức ĐÚNG
// một tham số thật — và tham số đó là
// object (ký tự đầu mã hoá '@'); khác
// khuôn thì chỉ ghi log, KHÔNG móc lớp đó
// (bài học #54). (C) LOG KHÂU VẼ: ghi ngay
// tại điểm áp mờ thật + kiểm lại sau 0.5
// giây xem lớp mờ còn trong cây của ô
// không.
static BOOL ZUSMenuGestureShapeOK(Method m) {
    if (!m) return NO;
    if (method_getNumberOfArguments(m) != 3) return NO;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != 'v') return NO;
    char a2[8] = {0};
    method_getArgumentType(m, 2, a2, sizeof(a2));
    return a2[0] == '@';
}

static void ZUSListMenuCaptureFromCell(__unsafe_unretained id cell, NSString *srcLabel); // khai báo trước (định nghĩa ở khối nút nổi bên dưới) — khâu bắt ô của khâu nút nổi; 1.4.47: chỉ còn đường quan sát viên ấn giữ gọi (qua view của cử chỉ), ba thân móc _handleMenuGesture: không bắt ô nữa
static void ZUSListForensicDump(NSString *whenLabel); // khai báo trước (định nghĩa ở khối pháp chứng bên dưới) — dump mọi cửa sổ của mọi scene, chỉ ghi log (1.4.49 đã bỏ phần cây layer)

static int gListMenuGestureFireCount = 0;
static void ZUSListMenuGestureLog(__unsafe_unretained id cell, __unsafe_unretained id arg) {
    if (gListMenuGestureFireCount >= 4) return;
    gListMenuGestureFireCount++;
    @try {
        long st = -1;
        if ([arg isKindOfClass:[UIGestureRecognizer class]]) st = (long)((UIGestureRecognizer *)arg).state;
        id model = ZUSListModelOfCell(cell);
        NSString *threadid = ZUSListThreadIDOfModel(model);
        ZUSLog(@"mờ danh sách: _handleMenuGesture: NỔ — ô %@, trạng thái cử chỉ=%ld, threadid=%@",
               NSStringFromClass([cell class]), st, threadid.length ? threadid : @"(chưa rõ)");
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: _handleMenuGesture: NỔ — ghi log lỗi (%@)", e.name);
    }
}

static void (*gListMenuGestureOrig1)(id, SEL, id) = NULL;
static void ZUSListMenuGestureHook1(id rcv, SEL _cmd, id arg) {
    if (gListMenuGestureOrig1) gListMenuGestureOrig1(rcv, _cmd, arg);
    ZUSListMenuGestureLog(rcv, arg);
}
static void (*gListMenuGestureOrig2)(id, SEL, id) = NULL;
static void ZUSListMenuGestureHook2(id rcv, SEL _cmd, id arg) {
    if (gListMenuGestureOrig2) gListMenuGestureOrig2(rcv, _cmd, arg);
    ZUSListMenuGestureLog(rcv, arg);
}
static void (*gListMenuGestureOrig3)(id, SEL, id) = NULL;
static void ZUSListMenuGestureHook3(id rcv, SEL _cmd, id arg) {
    if (gListMenuGestureOrig3) gListMenuGestureOrig3(rcv, _cmd, arg);
    ZUSListMenuGestureLog(rcv, arg);
}

static BOOL gListMenuGestureProbeInstalled = NO;
static NSMutableSet *gListMenuGestureHookedClasses = nil;
static void ZUSInstallMenuGestureProbeForClass(NSString *cn, IMP imp, IMP *slot) {
    if (!gListMenuGestureHookedClasses) gListMenuGestureHookedClasses = [NSMutableSet set];
    if ([gListMenuGestureHookedClasses containsObject:cn]) return;
    [gListMenuGestureHookedClasses addObject:cn];
    Class cell = NSClassFromString(cn);
    if (!cell) {
        ZUSLog(@"mờ danh sách: dò _handleMenuGesture: — không thấy lớp ô %@", cn);
        return;
    }
    SEL sel = sel_registerName("_handleMenuGesture:");
    Method m = class_getInstanceMethod(cell, sel);
    const char *enc = m ? method_getTypeEncoding(m) : NULL;
    ZUSLog(@"mờ danh sách: dò _handleMenuGesture: — lớp %@, mã hoá %@", cn, enc ? @(enc) : @"(không có method)");
    if (!ZUSMenuGestureShapeOK(m)) {
        ZUSLog(@"mờ danh sách: _handleMenuGesture: của %@ không đúng khuôn v@:@ — chỉ ghi log, KHÔNG gắn móc", cn);
        return;
    }
    MSHookMessageEx(cell, sel, imp, slot);
    ZUSLog(@"mờ danh sách: đã gắn móc log _handleMenuGesture: lên %@ (chỉ ghi log, gọi orig nguyên vẹn)", cn);
}

static void ZUSInstallMenuGestureProbe(void) {
    if (gListMenuGestureProbeInstalled) return;
    gListMenuGestureProbeInstalled = YES;
    NSMutableArray *names = [NSMutableArray array];
    if (gListCellClassName) [names addObject:gListCellClassName];
    for (NSString *cn in gListCellClassNames) if (![names containsObject:cn]) [names addObject:cn];
    IMP imps[3] = { (IMP)ZUSListMenuGestureHook1, (IMP)ZUSListMenuGestureHook2, (IMP)ZUSListMenuGestureHook3 };
    IMP *slots[3] = { (IMP *)&gListMenuGestureOrig1, (IMP *)&gListMenuGestureOrig2, (IMP *)&gListMenuGestureOrig3 };
    int idx = 0;
    for (NSString *cn in names) {
        if (idx >= 3) break;
        ZUSInstallMenuGestureProbeForClass(cn, imps[idx], slots[idx]);
        idx++;
    }
}

// ----- 1.4.46 (A) → 1.4.48 (A): TỪ CHÈN MỤC
// MENU SANG NÚT NỔI "LÀM MỜ / BỎ LÀM MỜ
// TIN NHẮN NÀY" -----
// 1.4.46/1.4.47: thân móc _handleMenuGesture:
// (về sau là quan sát viên ấn giữ) gọi khâu
// BẮT Ô (giữ ô weak + mã đoạn qua
// cachedItem) rồi hẹn hàm CHÈN ở +0.35/+0.9
// giây; hàm chèn chấm điểm hộp chứa mục
// trong cây con của ZDSOverlay và gắn dòng
// của ZUS (tag 0x5A55424D) xuống cuối hộp.
// Log 1.4.47 chốt ZDSOverlay RỖNG nên khâu
// chèn là đường chết — 1.4.48 xoá hẳn hàm
// chèn và thay bằng NÚT NỔI dưới thẻ ảnh
// chụp dòng (khối 1.4.48 (A) bên dưới);
// khâu bắt ô, các hàm đọc/ghi chỉ định,
// khâu đóng menu và tay chạm ghi chỉ định
// (nay qua ZUSListWriteDesignation dùng
// chung) giữ nguyên.
static void ZUSListBlurLayoutApply(__unsafe_unretained id rcv); // khai báo trước — thân áp mờ nằm ngay bên dưới khối này, tay chạm dùng để áp lại các ô đang hiện
static BOOL ZUSListModelIsGroup(__unsafe_unretained id model, NSInteger *rawOut); // khai báo trước (định nghĩa ở khối menu cũ bên dưới)
static void ZUSListMenuSetDesignated(NSString *cid, BOOL group, BOOL on); // khai báo trước (định nghĩa ở khối menu cũ bên dưới) — nhánh gương sổ uid cho đoạn 1-1
static void ZUSListMenuRefreshVisible(void); // khai báo trước (định nghĩa ở khối menu cũ bên dưới) — đường làm mới dự phòng khi không leo được tới UICollectionView
static void ZUSListMenuDismiss(UIWindow *win); // khai báo trước (định nghĩa ngay bên dưới khối nút nổi) — đóng menu ZDSOverlay, tay chạm nút nổi dùng
static void ZUSListPillRemove(NSString *reason); // khai báo trước (định nghĩa ở khối nút nổi bên dưới) — gỡ nút nổi + tắt đồng hồ canh
static void ZUSListWriteDesignation(NSString *tid, NSString *uid, BOOL group, BOOL on); // khai báo trước (định nghĩa ở khối nút nổi bên dưới) — ghi chỉ định mờ theo đúng đường bảng, các tay chạm dùng chung
static void ZUSListServeCleanup(NSString *reason); // khai báo trước (định nghĩa ở khối menu popup 1.4.49 bên dưới) — gỡ dòng trong popup (trả chiều cao hộp đã nới) lẫn nút nổi, tắt đồng hồ canh
static void ZUSListServePollStop(void); // khai báo trước (định nghĩa ở khối nút nổi bên dưới) — tắt đồng hồ thăm phục vụ 1.4.50
static void ZUSListServeWatchStart(void); // khai báo trước (định nghĩa ở khối nút nổi bên dưới) — bật khâu canh phục vụ 1.4.50 từ khâu bắt ô
static void ZUSListMenuWindowDismiss(UIWindow *menuWin); // khai báo trước (định nghĩa ở khối menu popup 1.4.49 bên dưới) — đóng menu qua cử chỉ chạm của _ZDSMenuContainerRootView, hụt thì ẩn thẳng cửa sổ menu
static void ZUSListScheduleVisibleReapply(void); // khai báo trước (định nghĩa ở khối 1.4.48 (C) cạnh ZUSListMenuRefreshVisible) — hẹn áp lại mờ trên các ô danh sách đang hiện

static __weak UIView *gListMenuCapCell = nil;
static NSString *gListMenuCapThreadID = nil;
static NSString *gListMenuCapUID = nil;
static BOOL gListMenuCapGroup = NO;
static BOOL gListMenuInjectOK = NO;
// 1.4.48: trạng thái nút nổi — thế hệ ấn
// giữ (mỗi lần bắt ô tăng một), đồng hồ
// canh 0.35 giây và view nút đang hiện
// (giữ weak; chủ sở hữu thật là cửa sổ).
static NSUInteger gListPillGen = 0;
static NSTimer *gListPillTimer = nil;
static __weak UIView *gListPillView = nil;
// 1.4.49: trạng thái phục vụ trong cửa sổ
// menu — cửa sổ menu đã bắt (weak), hộp
// popup đã nới (weak) + chiều cao gốc +
// cờ đã nới, dòng của ZUS trong popup
// (weak), số nhịp phục vụ của lượt ấn giữ
// này, và mốc cuộn danh sách lúc phục vụ
// (cho chốt cuộn của đồng hồ canh).
static __weak UIWindow *gListMenuWin = nil;
static __weak UIView *gListMenuHost = nil;
static CGFloat gListMenuHostOrigH = 0;
static BOOL gListMenuGrew = NO;
static __weak UIView *gListMenuRow = nil;
static int gListServeTry = 0;
static CGFloat gListScrollBaseY = 0;
static BOOL gListScrollBaseSet = NO;
// 1.4.50: khâu CANH PHỤC VỤ — đồng hồ thăm
// 0.1 giây (tối đa 1.5 giây) thay lịch cố
// định +0.35/+0.9 giây, và mốc thời gian
// bắt đầu lượt phục vụ (cho dòng log độ trễ).
static NSTimer *gListServePollTimer = nil;
static NSTimeInterval gListServeStartT = 0;

// Trạng thái chỉ định của một dòng theo ĐÚNG
// các đầu vào khâu áp mờ tra (cờ blurchat
// theo threadid, cờ blurchat theo uid, sổ
// uid) — nhãn của mục menu và quyết định
// bật/tắt khi chạm cùng đọc ở đây để không
// lệch nhau.
static BOOL ZUSListRowDesignated(NSString *tid, NSString *uid) {
    if (tid.length && ZUSPerChatBool(tid, @"blurchat")) return YES;
    if (uid.length && ZUSPerChatBool(uid, @"blurchat")) return YES;
    if (uid.length && [gBlurUidSet containsObject:uid]) return YES;
    return NO;
}

// KHÂU BẮT Ô: 1.4.46 bắt ô trong thân móc
// _handleMenuGesture: — log máy thật: móc
// gắn đủ cả ba lớp ô mà KHÔNG nổ một lần
// nào (cửa chết), ngữ cảnh bắt luôn trống.
// 1.4.47: bắt ô chuyển hẳn sang đường QUAN
// SÁT VIÊN ấn giữ (cửa đã chứng minh có nổ
// thật): quan sát viên leo từ view của cử
// chỉ (_zdsLongPressedGesture gắn trên
// InboxListItem) lên ô chứa nó rồi gọi hàm
// này — điền ĐÚNG các biến ngữ cảnh mà
// khâu hiện nút nổi đọc (gListMenuCapCell/
// ThreadID/UID/Group/InjectOK), trích mã
// đoạn qua đường cachedItem sẵn có; không
// trích được thì ghi rõ và bỏ qua. Ba thân
// móc _handleMenuGesture: từ bản này CHỈ
// ghi log (giữ giá trị điều tra mã hoá),
// không bắt ô nữa.
static void ZUSListMenuCaptureFromCell(__unsafe_unretained id cell, NSString *srcLabel) {
    @try {
        if (![cell isKindOfClass:[UIView class]]) return;
        id model = ZUSListModelOfCell(cell);
        NSString *tid = ZUSListThreadIDOfModel(model);
        if (!tid.length) {
            ZUSLog(@"mờ danh sách: nút nổi: bắt ô qua %@ nhưng không trích được threadid của ô, bỏ qua lần này", srcLabel);
            return;
        }
        gListMenuCapCell = (UIView *)cell;
        gListMenuCapThreadID = tid;
        gListMenuCapUID = ZUSListUidOfModel(model);
        NSInteger raw = -1;
        gListMenuCapGroup = ZUSListModelIsGroup(model, &raw);
        gListMenuInjectOK = NO;
        // 1.4.50: đếm nhịp phục vụ của lượt
        // này từ đầu — khâu canh thăm chỉ ép
        // bộ đếm lên 1 ở nhịp cuối (hết 1.5
        // giây) để hàm phục vụ chạy nốt một
        // lần tầng 1 rồi sang tầng 2 như cũ.
        gListServeTry = 0;
        // 1.4.48: lượt ấn giữ mới = thế hệ mới —
        // đồng hồ canh của nút nổi lượt trước
        // thấy thế hệ đổi sẽ tự gỡ nút cũ.
        gListPillGen++;
        ZUSLog(@"mờ danh sách: nút nổi: đã bắt ô qua %@ (threadid=%@, uid=%@, nhóm=%d), canh phục vụ menu mỗi 0.1 giây tối đa 1.5 giây (gắn dòng ngay khi popup hiện, hụt hẳn mới sang nút nổi)",
               srcLabel, tid, gListMenuCapUID.length ? gListMenuCapUID : @"(chưa rõ)", (int)gListMenuCapGroup);
        ZUSListServeWatchStart();
        // Pháp chứng nền (1.4.48 (D); 1.4.49
        // đã tỉa): dump mọi cửa sổ ở +1.5
        // giây, chỉ ghi log.
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            ZUSListForensicDump(@"+1.5 giây");
        });
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: nút nổi: bắt ô lỗi (%@)", e.name);
    }
}

// Tìm ZDSOverlay (bản thêm SAU CÙNG) trong
// các view tầng 1 của cửa sổ — cùng đường
// tra của bản dump ZDSOverlay 1.4.45.
static UIView *ZUSListFindZDSOverlay(UIWindow *win) {
    if (!win) return nil;
    if (!gListZDSOverlayClass) gListZDSOverlayClass = NSClassFromString(@"ZDSOverlay");
    if (!gListZDSOverlayClass) return nil;
    UIView *found = nil;
    for (UIView *s in win.subviews) if ([s isKindOfClass:gListZDSOverlayClass]) found = s;
    return found;
}

// ----- 1.4.49 (A)+(B): PHỤC VỤ TRONG CỬA SỔ
// MENU — TẦNG 1 GẮN DÒNG VÀO POPUP MẶC
// ĐỊNH, TẦNG 2 NÚT NỔI PHÍA TRÊN POPUP ---
// Pháp chứng 1.4.48 (log máy thật, 8 lần
// bắt gặp) chốt cấu trúc menu ấn giữ của
// Zalo: cửa sổ RIÊNG _ZDSMenuContainerWindow
// (level 499) → UITransitionView →
// UIDropShadowView → _ZDSMenuContainerRootView
// (phủ kín, có cử chỉ chạm riêng để đóng)
// → _ZDSMenuHighlightView +
// ZDSPopoverContainerView (240x306, vị trí
// thay đổi theo dòng được ấn) →
// ZDSMenuHostingView → ZDSAnimatableShapeView
// + UIView (nội dung SwiftUI) +
// ZDSPopoverBubbleView, và ZDSMenuArrowView.
// Các MỤC menu nằm trong nội dung SwiftUI
// đó — không tồn tại dạng view con, không
// có hộp chứa mục chung nào để chen vào,
// cũng không có nhãn mẫu dạng view. Vì
// vậy tầng 1 gắn dòng của ZUS làm view con
// CUỐI của chính ZDSPopoverContainerView
// (nằm dưới ZDSMenuHostingView trong hộp
// đã nới), nới chiều cao hộp thêm đúng
// chiều cao dòng. Khối này gồm: tra cửa
// sổ menu + duyệt cây lặp tường minh, dọn
// phục vụ dùng chung (gỡ dòng/nút + trả
// chiều cao), đóng menu qua cửa sổ menu,
// tầng 1 (gắn dòng + kiểm lại sống còn),
// tay chạm dòng, và hai hàm phụ cho tầng 2
// (đồng hồ canh + dựng nút dùng chung).
static Class gListMenuWinClass = Nil;
static Class ZUSListMenuWindowClass(void) {
    if (!gListMenuWinClass) gListMenuWinClass = NSClassFromString(@"_ZDSMenuContainerWindow");
    return gListMenuWinClass;
}

// Quét MỌI cửa sổ của MỌI scene đang nối
// (đúng đường liệt kê của pháp chứng
// 1.4.48) tìm cửa sổ menu; nhiều cửa sổ
// khớp thì lấy bản thêm sau cùng.
static UIWindow *ZUSListFindMenuWindow(void) {
    Class cls = ZUSListMenuWindowClass();
    if (!cls) return nil;
    UIWindow *found = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) {
            if ([w isKindOfClass:cls]) found = w;
        }
    }
    return found;
}

// Duyệt cây con bằng ngăn xếp tường minh
// (không đệ quy) tìm view đầu tiên thuộc
// lớp cls — dùng cho hộp popup và view
// gốc menu trong cửa sổ menu.
static UIView *ZUSListFindInTree(UIView *root, Class cls) {
    if (!root || !cls) return nil;
    NSMutableArray *stack = [NSMutableArray arrayWithObject:root];
    while (stack.count) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        if ([cur isKindOfClass:cls]) return cur;
        NSArray *subs = cur.subviews;
        for (NSInteger i = (NSInteger)subs.count - 1; i >= 0; i--) [stack addObject:subs[i]];
    }
    return nil;
}

// contentOffset.y hiện tại của
// UICollectionView danh sách (leo từ ô đã
// bắt lên); không leo được thì trả NO.
static BOOL ZUSListInboxOffsetY(CGFloat *outY) {
    UIView *cell = gListMenuCapCell;
    for (UIView *p = cell; p; p = p.superview) {
        if ([p isKindOfClass:[UICollectionView class]]) {
            if (outY) *outY = ((UICollectionView *)p).contentOffset.y;
            return YES;
        }
    }
    return NO;
}

// Bật đồng hồ canh 0.25 giây cho lượt phục
// vụ vừa dựng (dòng trong popup hoặc nút
// nổi) và ghi mốc cuộn danh sách lúc này
// cho chốt cuộn của nhịp canh.
static void ZUSListStartWatchdog(void) {
    if (gListPillTimer) { [gListPillTimer invalidate]; gListPillTimer = nil; }
    CGFloat oy = 0;
    gListScrollBaseSet = ZUSListInboxOffsetY(&oy);
    if (gListScrollBaseSet) gListScrollBaseY = oy;
    gListPillTimer = [NSTimer scheduledTimerWithTimeInterval:0.25 target:ZUSFeatureHandlerShared() selector:@selector(zus_listPillWatch:) userInfo:@(gListPillGen) repeats:YES];
}

// DỌN PHỤC VỤ dùng chung của đồng hồ canh
// và hai tay chạm: tắt đồng hồ, gỡ nút nổi
// (qua hàm gỡ sẵn có), gỡ dòng trong popup
// và TRẢ chiều cao gốc cho hộp popup nếu
// lượt này đã nới (hộp còn tồn tại mới
// trả), xoá ngữ cảnh cửa sổ menu + mốc
// cuộn. Lý do khác nil thì ghi log.
static void ZUSListServeCleanup(NSString *reason) {
    ZUSListServePollStop();
    ZUSListPillRemove(nil);
    if (gListMenuRow) {
        [gListMenuRow removeFromSuperview];
        gListMenuRow = nil;
    }
    if (gListMenuGrew && gListMenuHost) {
        CGRect f = gListMenuHost.frame;
        f.size.height = gListMenuHostOrigH;
        gListMenuHost.frame = f;
    }
    gListMenuGrew = NO;
    gListMenuHost = nil;
    gListMenuHostOrigH = 0;
    gListMenuWin = nil;
    gListScrollBaseSet = NO;
    if (reason) ZUSLog(@"mờ danh sách: tự gỡ — %@", reason);
}

// ĐÓNG MENU QUA CỬA SỔ MENU: ưu tiên bắn
// target/action của cử chỉ chạm gắn trên
// _ZDSMenuContainerRootView (cử chỉ chạm
// ra ngoài để đóng của chính Zalo — đọc
// bằng đường bóc targets sẵn có của pháp
// chứng 1.4.44); không đường nào đọc được
// thì ẩn thẳng cửa sổ menu. Đường nào
// cũng ghi log.
static void ZUSListMenuWindowDismiss(UIWindow *menuWin) {
    if (!menuWin) {
        ZUSLog(@"mờ danh sách: đóng menu — cửa sổ menu đã biến mất, không cần đóng");
        return;
    }
    Class rootCls = NSClassFromString(@"_ZDSMenuContainerRootView");
    UIView *root = rootCls ? ZUSListFindInTree(menuWin, rootCls) : nil;
    if (root) {
        for (UIGestureRecognizer *gr in root.gestureRecognizers) {
            if (![gr isKindOfClass:[UITapGestureRecognizer class]]) continue;
            NSArray *wraps = nil;
            @try { wraps = [gr valueForKey:@"targets"]; } @catch (NSException *e) {}
            if (![wraps isKindOfClass:[NSArray class]]) continue;
            for (id w in wraps) {
                id tgt = nil;
                SEL act = NULL;
                if (!ZUSListWrapperTargetAction(w, &tgt, &act) || !tgt || !act) continue;
                @try {
                    ((void (*)(id, SEL, id))objc_msgSend)(tgt, act, gr);
                    ZUSLog(@"mờ danh sách: đóng menu — đã bắn %@ -> %@ của cử chỉ chạm trên _ZDSMenuContainerRootView", NSStringFromClass([tgt class]), NSStringFromSelector(act));
                    return;
                } @catch (NSException *e) {}
            }
        }
    }
    menuWin.hidden = YES;
    ZUSLog(@"mờ danh sách: đóng menu — không đọc được cử chỉ chạm của view gốc menu, ẩn thẳng cửa sổ menu");
}

// TẦNG 1 — GẮN DÒNG VÀO POPUP MẶC ĐỊNH:
// tìm cửa sổ menu → hộp ZDSPopoverContainerView
// trong đó → gắn dòng của ZUS (tag
// 0x5A55424F) làm view con cuối của hộp,
// đặt ngay dưới chiều cao gốc, rồi NỚI
// chiều cao hộp thêm đúng chiều cao dòng
// (ghi chiều cao gốc + cờ đã nới cho khâu
// dọn). Cỡ chữ theo nhãn mẫu đầu tiên tìm
// thấy trong hộp (pháp chứng: các mục là
// SwiftUI nên thường không có — hụt thì
// hệ thống 15); cao dòng 44. Hộp đang mờ
// (alpha < 0.05 — giữa hoạt cảnh mở/đóng)
// thì coi như chưa sẵn sàng, trả NO để
// nhịp sau thử lại. Thành công: ghi khung
// popup trước/sau, bật đồng hồ canh, hẹn
// kiểm lại sống còn ở +0.5 giây (chỉ ghi
// log), trả YES.
static BOOL ZUSListMenuRowServe(void) {
    NSString *tid = gListMenuCapThreadID;
    if (!tid.length) return NO;
    UIWindow *menuWin = ZUSListFindMenuWindow();
    if (!menuWin) {
        ZUSLog(@"mờ danh sách: dòng trong popup: chưa thấy cửa sổ menu (_ZDSMenuContainerWindow), nhịp này chưa gắn được (threadid=%@)", tid);
        return NO;
    }
    Class popCls = NSClassFromString(@"ZDSPopoverContainerView");
    UIView *pop = popCls ? ZUSListFindInTree(menuWin, popCls) : nil;
    if (!pop) {
        ZUSLog(@"mờ danh sách: dòng trong popup: cửa sổ menu có nhưng chưa thấy ZDSPopoverContainerView (threadid=%@)", tid);
        return NO;
    }
    if (pop.hidden || pop.alpha < 0.05) {
        ZUSLog(@"mờ danh sách: dòng trong popup: hộp popup đang mờ (giữa hoạt cảnh), nhịp này chưa gắn được (threadid=%@)", tid);
        return NO;
    }
    // Dòng sót của lượt phục vụ trước (hộp
    // bị Zalo dùng lại) thì dọn sạch trước
    // khi gắn dòng mới.
    if ([pop viewWithTag:0x5A55424F]) ZUSListServeCleanup(nil);
    UIView *sample = ZUSListFindInTree(pop, [UILabel class]);
    UIFont *font = ([sample isKindOfClass:[UILabel class]] && ((UILabel *)sample).font) ? ((UILabel *)sample).font : [UIFont systemFontOfSize:15];
    CGFloat rowH = 44;
    CGRect before = pop.frame;
    CGFloat origH = before.size.height;
    BOOL desig = ZUSListRowDesignated(tid, gListMenuCapUID);
    UIView *row = [[UIView alloc] initWithFrame:CGRectMake(0, origH, before.size.width, rowH)];
    row.tag = 0x5A55424F;
    row.backgroundColor = [UIColor whiteColor];
    row.userInteractionEnabled = YES;
    UIView *sep = [[UIView alloc] initWithFrame:CGRectMake(0, 0, before.size.width, 0.5)];
    sep.backgroundColor = [UIColor colorWithWhite:0.85 alpha:1.0];
    sep.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    [row addSubview:sep];
    UILabel *lb = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, before.size.width - 32, rowH)];
    lb.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    lb.text = desig ? @"Bỏ làm mờ tin nhắn này" : @"Làm mờ tin nhắn này";
    lb.font = font;
    lb.textColor = [UIColor colorWithWhite:0.08 alpha:1.0];
    [row addSubview:lb];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:ZUSFeatureHandlerShared() action:@selector(zus_listMenuRowTap:)];
    [row addGestureRecognizer:tap];
    [pop addSubview:row];
    CGRect after = before;
    after.size.height = origH + rowH;
    pop.frame = after;
    gListMenuWin = menuWin;
    gListMenuHost = pop;
    gListMenuHostOrigH = origH;
    gListMenuGrew = YES;
    gListMenuRow = row;
    gListMenuInjectOK = YES;
    ZUSListStartWatchdog();
    ZUSLog(@"mờ danh sách: dòng trong popup: đã gắn — threadid=%@, khung popup trước %@, sau %@, chữ='%@'",
           tid, NSStringFromCGRect(before), NSStringFromCGRect(after), lb.text);
    ZUSLog(@"mờ danh sách: phục vụ bằng: dòng trong popup (sau %.2f giây)", gListServeStartT > 0 ? ([[NSDate date] timeIntervalSince1970] - gListServeStartT) : 0);
    // Kiểm lại sống còn ở +0.5 giây — chỉ
    // ghi log: dòng còn trong cây không,
    // chiều cao hộp đã nới còn giữ không.
    __weak UIView *wRow = row;
    __weak UIView *wPop = pop;
    CGFloat wantH = origH + rowH;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        BOOL alive = (wRow && wRow.superview) ? YES : NO;
        CGFloat dh = wPop ? (wPop.frame.size.height - wantH) : 999;
        if (dh < 0) dh = -dh;
        BOOL held = (wPop && dh < 0.6) ? YES : NO;
        ZUSLog(@"mờ danh sách: dòng trong popup: kiểm lại +0.5s — còn=%d, chiều cao giữ=%d", alive ? 1 : 0, held ? 1 : 0);
    });
    return YES;
}

// TAY CHẠM của dòng trong popup: ghi chỉ
// định theo đúng đường bảng, áp/gỡ mờ
// ngay (ô đã bắt trước, rồi lịch áp lại
// các ô đang hiện), dọn phục vụ, đóng
// menu (đường cửa sổ menu trước, kèm
// khâu đóng overlay sẵn có lên cửa sổ
// chính) và dọn ngữ cảnh đã bắt.
static void ZUSListMenuRowTapHandler(UIGestureRecognizer *gr) {
    @try {
        NSString *tid = gListMenuCapThreadID;
        NSString *uid = gListMenuCapUID;
        BOOL group = gListMenuCapGroup;
        if (!tid.length) {
            ZUSLog(@"mờ danh sách: dòng trong popup: đã bấm nhưng không rõ đoạn, bỏ qua");
            return;
        }
        BOOL was = ZUSListRowDesignated(tid, uid);
        BOOL on = !was;
        ZUSListWriteDesignation(tid, uid, group, on);
        ZUSLog(@"mờ danh sách: dòng trong popup: đã bấm — %@ → %@", tid, on ? @"đã chỉ định mờ" : @"đã bỏ mờ");
        UIView *cell = gListMenuCapCell;
        if (cell) ZUSListBlurLayoutApply(cell);
        ZUSListScheduleVisibleReapply();
        UIWindow *menuWin = gListMenuWin ?: gr.view.window;
        ZUSListServeCleanup(nil);
        ZUSListMenuWindowDismiss(menuWin);
        ZUSListMenuDismiss(ZUSKeyWindow());
        gListMenuCapCell = nil;
        gListMenuCapThreadID = nil;
        gListMenuCapUID = nil;
        gListMenuCapGroup = NO;
        gListMenuInjectOK = NO;
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: dòng trong popup: chạm lỗi (%@)", e.name);
    }
}

// Dựng THẺ NÚT NỔI dùng chung cho cả hai
// vị trí đặt của tầng 2 (trong cửa sổ
// menu / trong cửa sổ chính): thẻ kính mờ
// tối bo tròn, tag 0x5A55424E, nhãn chữ
// theo trạng thái chỉ định, gắn sẵn tay
// chạm của nút nổi. Khung do nơi gọi đặt.
static UIVisualEffectView *ZUSListMakePill(BOOL desig) {
    UIVisualEffectView *pill = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];
    pill.tag = 0x5A55424E;
    pill.layer.cornerRadius = 22;
    pill.layer.masksToBounds = YES;
    pill.userInteractionEnabled = YES;
    UILabel *lb = [[UILabel alloc] initWithFrame:CGRectZero];
    lb.text = desig ? @"Bỏ làm mờ tin nhắn này" : @"Làm mờ tin nhắn này";
    lb.textColor = [UIColor whiteColor];
    lb.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    lb.textAlignment = NSTextAlignmentCenter;
    [pill.contentView addSubview:lb];
    lb.frame = pill.contentView.bounds;
    lb.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:ZUSFeatureHandlerShared() action:@selector(zus_listPillTap:)];
    [pill addGestureRecognizer:tap];
    return pill;
}

// ----- 1.4.48 (A): NÚT NỔI "LÀM MỜ / BỎ LÀM
// MỜ TIN NHẮN NÀY" THAY KHÂU CHÈN MENU -----
// Log 1.4.47 chốt: ZDSOverlay là view RỖNG
// (dump cây con = đúng 1 view là chính nó)
// và thẻ ảnh chụp dòng là view con TRỰC
// TIẾP của cửa sổ, đứng cạnh overlay — menu
// thật của Zalo không nằm trong cây view
// của cửa sổ chính ở các mốc đã dump, nên
// hai vòng chèn mục (1.4.46/1.4.47) đều
// trượt ("không ứng viên nào"). Bản này BỎ
// hẳn khâu chèn (chấm điểm hộp chứa + gắn
// dòng vào overlay, cùng các hàm phụ chỉ
// nó dùng — đã xoá), giữ nguyên khâu bắt ô
// (ZUSListMenuCaptureFromCell), các hàm
// đọc/ghi chỉ định và khâu đóng menu; thay
// vào đó: sau khi bắt được ô có threadid,
// ở +0.35/+0.9 giây hiện một NÚT NỔI ngay
// dưới thẻ ảnh chụp dòng — thẻ kính mờ tối
// (UIVisualEffectView style Dark, bo tròn)
// chứa nhãn "Làm mờ tin nhắn này" / "Bỏ
// làm mờ tin nhắn này" theo trạng thái chỉ
// định hiện tại, tag 0x5A55424E, cao 44,
// rộng bằng thẻ ảnh, x thẳng thẻ. Chạm
// nút: ghi chỉ định theo đúng đường bảng
// (hàm ZUSListWriteDesignation tách từ
// tay chạm cũ), áp lại ngay, đóng menu,
// gỡ nút. Một đồng hồ canh 0.35 giây tự
// gỡ nút khi menu đóng (ZDSOverlay biến
// mất) hoặc có lượt ấn giữ mới (thế hệ
// đổi). Nút chỉ hiện qua đúng đường bắt ô
// này, không có threadid đã bắt thì không
// bao giờ hiện.
// 1.4.49: khâu phục vụ trong khối này
// viết lại thành hai tầng — ưu tiên gắn
// dòng vào popup mặc định (khối menu
// popup 1.4.49 ngay phía trên), nút nổi
// thành TẦNG DỰ PHÒNG (trong cửa sổ menu
// phía trên popup, hụt nữa mới về khuôn
// cửa sổ chính ở đây); đồng hồ canh 0.25
// giây viết lại điều kiện (canh cửa sổ
// menu + chốt cuộn).

// Tìm thẻ ảnh chụp dòng trong các view con
// TRỰC TIẾP của cửa sổ: UIImageView rộng
// 300..390, cao 40..130, đang hiện, đứng
// cạnh một ZDSOverlay (mẫu máy thật: thẻ
// 366x72 ở {12, 454}); nhiều ứng viên thì
// lấy thẻ giao nhiều nhất với khung cửa
// sổ của ô đã bắt.
static UIView *ZUSListFindSnapshotCard(UIWindow *win, UIView *capCell) {
    if (!win) return nil;
    if (!gListZDSOverlayClass) gListZDSOverlayClass = NSClassFromString(@"ZDSOverlay");
    if (!gListZDSOverlayClass) return nil;
    BOOL hasOverlay = NO;
    for (UIView *s in win.subviews) if ([s isKindOfClass:gListZDSOverlayClass]) { hasOverlay = YES; break; }
    if (!hasOverlay) return nil;
    CGRect cellW = CGRectZero;
    if (capCell) { @try { cellW = [capCell convertRect:capCell.bounds toView:nil]; } @catch (NSException *e) {} }
    UIView *best = nil;
    CGFloat bestInter = -1;
    for (UIView *s in win.subviews) {
        if (![s isKindOfClass:[UIImageView class]]) continue;
        if (s.hidden || s.alpha < 0.05) continue;
        CGRect f = s.frame;
        if (f.size.width < 300 || f.size.width > 390 || f.size.height < 40 || f.size.height > 130) continue;
        CGFloat inter = 0;
        if (!CGRectIsEmpty(cellW)) {
            CGRect isect = CGRectIntersection(f, cellW);
            if (!CGRectIsNull(isect)) inter = isect.size.width * isect.size.height;
        }
        if (!best || inter > bestInter) { best = s; bestInter = inter; }
    }
    return best;
}

// Gỡ nút nổi (nếu đang hiện) + tắt đồng hồ
// canh; lý do khác nil thì ghi log — các
// đường tự gỡ truyền lý do, đường chạm gỡ
// lặng (đã có dòng log riêng của cú chạm).
static void ZUSListPillRemove(NSString *reason) {
    if (gListPillTimer) { [gListPillTimer invalidate]; gListPillTimer = nil; }
    UIView *pill = gListPillView;
    if (!pill) return;
    [pill removeFromSuperview];
    gListPillView = nil;
    if (reason) ZUSLog(@"mờ danh sách: nút nổi: tự gỡ — %@", reason);
}

// ----- 1.4.50 (b): KHÂU CANH PHỤC VỤ MENU
// — SỬA TRỄ NHỊP -----
// Log 1.4.49 (phiên 19:31): nhịp phục vụ
// đầu +0.35 giây chạy khi cửa sổ menu còn
// CHƯA dựng ("chưa thấy cửa sổ menu
// (_ZDSMenuContainerWindow), nhịp này chưa
// gắn được") nên dòng chỉ đáp ở nhịp +0.9
// giây — mắt thường thấy dòng hiện trễ một
// nhịp sau popup. Nay bỏ lịch cố định: sau
// khi bắt ô, một đồng hồ thăm 0.1 giây chạy
// tối đa 1.5 giây; mỗi nhịp chỉ KIỂM TRA
// TỒN TẠI lặng (cửa sổ menu + hộp popup đã
// hiện và không mờ — đúng ngưỡng sẵn sàng
// của chính hàm gắn dòng, nhưng không đi
// qua hàm gắn để khỏi ghi log hụt mỗi
// nhịp); thấy đủ là tắt canh và gọi ĐÚNG
// hàm gắn dòng cũ. Hết 1.5 giây mà cửa sổ
// không hề hiện: chạy MỘT lần hàm phục vụ
// cũ với bộ đếm nhịp ép lên 1 — hàm đó thử
// nốt tầng 1 lần cuối rồi sang tầng 2 (nút
// nổi) đúng khuôn cũ. Chốt thế hệ ấn giữ
// giữ nguyên (lượt mới tự thay thế); đồng
// hồ canh tự gỡ 0.25 giây sau khi phục vụ
// giữ nguyên không đổi một dòng.
static void ZUSListServePollStop(void) {
    if (gListServePollTimer) { [gListServePollTimer invalidate]; gListServePollTimer = nil; }
}

static void ZUSListServePollArm(void) {
    ZUSListServePollStop();
    gListServePollTimer = [NSTimer scheduledTimerWithTimeInterval:0.1 target:ZUSFeatureHandlerShared() selector:@selector(zus_listServePoll:) userInfo:@(gListPillGen) repeats:YES];
}

static void ZUSListServePollTick(NSTimer *t) {
    NSUInteger gen = [t.userInfo unsignedIntegerValue];
    if (gen != gListPillGen || gListMenuInjectOK || !gListMenuCapThreadID.length) {
        if (gListServePollTimer == t) gListServePollTimer = nil;
        [t invalidate];
        return;
    }
    @try {
        NSTimeInterval el = [[NSDate date] timeIntervalSince1970] - gListServeStartT;
        UIWindow *menuWin = ZUSListFindMenuWindow();
        Class popCls = NSClassFromString(@"ZDSPopoverContainerView");
        UIView *pop = (menuWin && popCls) ? ZUSListFindInTree(menuWin, popCls) : nil;
        if (pop && !pop.hidden && pop.alpha >= 0.05) {
            ZUSListServePollStop();
            if (ZUSListMenuRowServe()) return;
            el = [[NSDate date] timeIntervalSince1970] - gListServeStartT;
            if (el < 1.5) { ZUSListServePollArm(); return; }
        }
        if (el >= 1.5) {
            ZUSListServePollStop();
            gListServeTry = 1;
            ZUSListPillShowAttempt();
        }
    } @catch (NSException *e) {
        ZUSListServePollStop();
    }
}

static void ZUSListServeWatchStart(void) {
    gListServeStartT = [[NSDate date] timeIntervalSince1970];
    ZUSListServePollArm();
}

// MỘT NHỊP PHỤC VỤ MENU (1.4.50: do khâu
// canh thăm 0.1 giây gọi ngay khi popup
// vừa hiện, hoặc gọi một lần cuối khi hết
// 1.5 giây canh; nhịp sau thành công thừa
// thì tự thôi nhờ chốt).
// 1.4.49 viết lại thành HAI TẦNG: cả hai
// nhịp đều thử TẦNG 1 trước (gắn dòng vào
// popup mặc định — khối menu popup 1.4.49
// ngay trên); chỉ khi nhịp cuối (1.4.50:
// hết 1.5 giây canh) mà tầng 1 vẫn hụt mới sang TẦNG
// 2 — nút nổi: ưu tiên đặt TRONG cửa sổ
// menu, phía TRÊN popup (y = đỉnh popup
// − 54, x/rộng theo popup, đưa lên trước
// nhất trong view gốc menu); cửa sổ menu
// cũng không có thì ngã về khuôn 1.4.48
// trong cửa sổ chính (dưới thẻ ảnh chụp
// dòng, thẻ gần đáy thì nhảy lên trên
// thẻ). Mỗi lượt ấn giữ chỉ một tầng
// hiện.
static void ZUSListPillShowAttempt(void) {
    if (gListMenuInjectOK) return;
    gListServeTry++;
    @try {
        NSString *tid = gListMenuCapThreadID;
        if (!tid.length) {
            ZUSLog(@"mờ danh sách: nút nổi: chưa có threadid đã bắt, bỏ qua nhịp này");
            return;
        }
        // TẦNG 1: gắn dòng vào popup mặc định.
        if (ZUSListMenuRowServe()) return;
        if (gListServeTry < 2) {
            ZUSLog(@"mờ danh sách: nút nổi: nhịp này chưa gắn được dòng trong popup, chờ nhịp sau thử lại trước (threadid=%@)", tid);
            return;
        }
        BOOL desig = ZUSListRowDesignated(tid, gListMenuCapUID);
        // TẦNG 2a: nút nổi trong cửa sổ
        // menu, phía trên popup.
        UIWindow *menuWin = ZUSListFindMenuWindow();
        Class popCls = NSClassFromString(@"ZDSPopoverContainerView");
        UIView *pop = (menuWin && popCls) ? ZUSListFindInTree(menuWin, popCls) : nil;
        if (menuWin && pop && !pop.hidden && pop.alpha >= 0.05) {
            Class rootCls = NSClassFromString(@"_ZDSMenuContainerRootView");
            UIView *host = rootCls ? ZUSListFindInTree(menuWin, rootCls) : nil;
            if (!host) host = menuWin;
            CGRect pf = [pop convertRect:pop.bounds toView:host];
            CGFloat y = pf.origin.y - 54;
            if (y < 8) y = CGRectGetMaxY(pf) + 10;
            ZUSListPillRemove(nil);
            UIVisualEffectView *pill = ZUSListMakePill(desig);
            pill.frame = CGRectMake(pf.origin.x, y, pf.size.width, 44);
            [host addSubview:pill];
            [host bringSubviewToFront:pill];
            gListMenuWin = menuWin;
            gListPillView = pill;
            gListMenuInjectOK = YES;
            ZUSListStartWatchdog();
            ZUSLog(@"mờ danh sách: nút nổi: đã hiện trong cửa sổ menu, phía trên popup — threadid=%@, khung popup %@, khung nút %@, chữ='%@'",
                   tid, NSStringFromCGRect(pf), NSStringFromCGRect(pill.frame), desig ? @"Bỏ làm mờ tin nhắn này" : @"Làm mờ tin nhắn này");
            ZUSLog(@"mờ danh sách: phục vụ bằng: nút nổi phía trên popup");
            return;
        }
        // TẦNG 2b: khuôn 1.4.48 trong cửa
        // sổ chính — dưới thẻ ảnh chụp dòng.
        UIWindow *win = gListMenuCapCell ? gListMenuCapCell.window : ZUSKeyWindow();
        if (!win) {
            ZUSLog(@"mờ danh sách: nút nổi: không có cửa sổ, bỏ qua nhịp này (threadid=%@)", tid);
            return;
        }
        UIView *overlay = ZUSListFindZDSOverlay(win);
        if (!overlay) {
            ZUSLog(@"mờ danh sách: nút nổi: chưa thấy ZDSOverlay trên cửa sổ, bỏ qua nhịp này (threadid=%@)", tid);
            return;
        }
        UIView *card = ZUSListFindSnapshotCard(win, gListMenuCapCell);
        if (!card) {
            ZUSLog(@"mờ danh sách: nút nổi: chưa thấy thẻ ảnh chụp dòng trên cửa sổ, bỏ qua nhịp này (threadid=%@)", tid);
            return;
        }
        ZUSListPillRemove(nil);
        UIVisualEffectView *pill = ZUSListMakePill(desig);
        CGFloat y = CGRectGetMaxY(card.frame) + 10;
        if (y + 44 > win.bounds.size.height - 90) y = CGRectGetMinY(card.frame) - 54;
        pill.frame = CGRectMake(card.frame.origin.x, y, card.frame.size.width, 44);
        [win addSubview:pill];
        gListPillView = pill;
        gListMenuInjectOK = YES;
        ZUSListStartWatchdog();
        ZUSLog(@"mờ danh sách: nút nổi: đã hiện — threadid=%@, khung thẻ %@, khung nút %@, chữ='%@'",
               tid, NSStringFromCGRect(card.frame), NSStringFromCGRect(pill.frame), desig ? @"Bỏ làm mờ tin nhắn này" : @"Làm mờ tin nhắn này");
        ZUSLog(@"mờ danh sách: phục vụ bằng: nút nổi trên thẻ ảnh (không có cửa sổ menu)");
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: nút nổi: hiện lỗi (%@)", e.name);
    }
}

// NHỊP CANH (đồng hồ 0.25 giây gọi qua
// ZUSFeatureHandler; 1.4.49 viết lại —
// bản 1.4.48 canh "ZDSOverlay còn trong
// cửa sổ chính" mà overlay đó thường trú
// nên trên máy thật không tự gỡ được lần
// nào, nút sống mãi sang cả màn chat):
// cả dòng lẫn nút đều đã mất thì tắt
// đồng hồ; thế hệ ấn giữ đổi thì dọn theo
// lý do lượt mới; điều kiện chính nay là
// CỬA SỔ MENU đã bắt (weak) — bị ẩn hoặc
// alpha < 0.05 thì dọn "menu đã đóng"
// (cửa sổ bị huỷ hẳn thì phần tử phục vụ
// nằm trong nó cũng mất theo, nhịp trên
// đã tự tắt); lượt phục vụ không bắt
// được cửa sổ menu (nút nổi khuôn cửa sổ
// chính) thì giữ điều kiện cũ theo
// ZDSOverlay. Kèm CHỐT CUỘN:
// contentOffset.y của danh sách lệch mốc
// lúc phục vụ quá 2pt thì dọn "đã cuộn
// danh sách".
static void ZUSListPillWatchTick(NSTimer *t) {
    NSUInteger gen = [t.userInfo unsignedIntegerValue];
    BOOL rowUp = (gListMenuRow && gListMenuRow.superview) ? YES : NO;
    BOOL pillUp = (gListPillView && gListPillView.superview) ? YES : NO;
    if (!rowUp && !pillUp) {
        [t invalidate];
        if (gListPillTimer == t) gListPillTimer = nil;
        return;
    }
    if (gen != gListPillGen) {
        ZUSListServeCleanup(@"lượt ấn giữ mới thay thế");
        return;
    }
    UIWindow *mw = gListMenuWin;
    if (mw) {
        if (mw.hidden || mw.alpha < 0.05) {
            ZUSListServeCleanup(@"menu đã đóng");
            return;
        }
    } else {
        UIView *shown = gListPillView ? gListPillView : gListMenuRow;
        UIWindow *win = shown ? shown.window : nil;
        if (!win || !ZUSListFindZDSOverlay(win)) {
            ZUSListServeCleanup(@"menu đã đóng");
            return;
        }
    }
    if (gListScrollBaseSet) {
        CGFloat oy = 0;
        if (ZUSListInboxOffsetY(&oy)) {
            CGFloat d = oy - gListScrollBaseY;
            if (d < 0) d = -d;
            if (d > 2.0) {
                ZUSListServeCleanup(@"đã cuộn danh sách");
                return;
            }
        }
    }
}

// GHI CHỈ ĐỊNH — đúng đường bảng ZUS, tách
// nguyên văn từ bước (i) của tay chạm dòng
// menu cũ để cả hai tay chạm dùng chung:
// cờ blurchat theo đoạn trong kho perChat
// (bật ghi @YES, tắt xoá khoá), ghi kho +
// rung chuông Darwin + nạp lại cài đặt;
// đoạn 1-1 có uid thì gương thêm sổ uid
// bằng đúng nhánh 1-1 của
// ZUSListMenuSetDesignated.
static void ZUSListWriteDesignation(NSString *tid, NSString *uid, BOOL group, BOOL on) {
    NSMutableDictionary *per = [gPerChat mutableCopy] ?: [NSMutableDictionary dictionary];
    NSMutableDictionary *entry = [per[tid] mutableCopy] ?: [NSMutableDictionary dictionary];
    if (on) entry[@"blurchat"] = @YES;
    else [entry removeObjectForKey:@"blurchat"];
    if (entry.count) per[tid] = entry;
    else [per removeObjectForKey:tid];
    ZUSWriteSharedValue(ZUS_KEY_PERCHAT, per);
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
    ZUSLoadPrefs();
    if (!group && uid.length && ![uid isEqualToString:tid]) ZUSListMenuSetDesignated(uid, NO, on);
}

// TAY CHẠM của nút nổi: ghi chỉ định theo
// đúng đường bảng, áp/gỡ mờ ngay (ô đã bắt
// trước, rồi lịch áp lại các ô đang hiện),
// đóng menu, gỡ nút và dọn ngữ cảnh đã bắt.
static void ZUSListPillTapHandler(UIGestureRecognizer *gr) {
    @try {
        NSString *tid = gListMenuCapThreadID;
        NSString *uid = gListMenuCapUID;
        BOOL group = gListMenuCapGroup;
        if (!tid.length) {
            ZUSLog(@"mờ danh sách: nút nổi: đã bấm nhưng không rõ đoạn, bỏ qua");
            ZUSListPillRemove(nil);
            return;
        }
        BOOL was = ZUSListRowDesignated(tid, uid);
        BOOL on = !was;
        ZUSListWriteDesignation(tid, uid, group, on);
        ZUSLog(@"mờ danh sách: nút nổi: đã bấm — %@ → %@", tid, on ? @"đã chỉ định mờ" : @"đã bỏ mờ");
        UIView *cell = gListMenuCapCell;
        if (cell) ZUSListBlurLayoutApply(cell);
        ZUSListScheduleVisibleReapply();
        UIWindow *win = gr.view.window ?: (cell ? cell.window : ZUSKeyWindow());
        ZUSListServeCleanup(nil);
        // 1.4.49: nút có thể nằm trong cửa
        // sổ menu (tầng 2) — đóng theo đúng
        // cửa sổ chủ: đường cửa sổ menu
        // trước, kèm khâu đóng overlay sẵn
        // có lên cửa sổ chính; nút ở cửa sổ
        // chính thì giữ đúng đường cũ.
        Class mwCls = ZUSListMenuWindowClass();
        if (win && mwCls && [win isKindOfClass:mwCls]) {
            ZUSListMenuWindowDismiss(win);
            ZUSListMenuDismiss(ZUSKeyWindow());
        } else {
            ZUSListMenuDismiss(win);
        }
        gListMenuCapCell = nil;
        gListMenuCapThreadID = nil;
        gListMenuCapUID = nil;
        gListMenuCapGroup = NO;
        gListMenuInjectOK = NO;
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: nút nổi: chạm lỗi (%@)", e.name);
    }
}

// ----- 1.4.48 (D) → 1.4.49 ĐÃ TỈA: PHÁP
// CHỨNG NỀN (CHỈ GHI LOG) -----
// Bản 1.4.48 dump ở +1.5/+2.5 giây: MỌI
// cửa sổ của MỌI scene đang nối (lớp,
// level, khung, cây con sâu tối đa 6, tối
// đa 250 view mỗi cửa sổ; cửa sổ không
// phải ZARootWindow đánh dấu ">>>") + cây
// CALayer của ZDSOverlay. Chính dump mọi
// cửa sổ đó đã tìm thấy menu thật (cửa sổ
// _ZDSMenuContainerWindow) cho 1.4.49.
// 1.4.49 TỈA: bỏ nhịp dump +2.5 giây (ở
// khâu bắt ô) và bỏ hẳn phần dump cây
// CALayer (chốt là đường chết: cây chỉ có
// đúng 1 layer là layer của chính
// overlay); giữ nguyên dump mọi cửa sổ ở
// +1.5 giây. Thuần ghi log, không đổi
// hành vi nào.
static void ZUSListForensicDump(NSString *whenLabel) {
    @try {
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            for (UIWindow *w in ((UIWindowScene *)scene).windows) {
                BOOL isRoot = [NSStringFromClass([w class]) isEqualToString:@"ZARootWindow"];
                ZUSLog(@"%@pháp chứng 1.4.49 (%@): cửa sổ %@ level=%.1f khung %@ — cây con:",
                       isRoot ? @"" : @">>> ", whenLabel, NSStringFromClass([w class]), (double)w.windowLevel, NSStringFromCGRect(w.frame));
                NSMutableArray *views = [NSMutableArray array];
                NSMutableArray *depths = [NSMutableArray array];
                NSMutableArray *stack = [NSMutableArray arrayWithObject:w];
                NSMutableArray *dstack = [NSMutableArray arrayWithObject:@0];
                while (stack.count && views.count < 250) {
                    UIView *cur = stack.lastObject;
                    [stack removeLastObject];
                    NSNumber *dep = dstack.lastObject;
                    [dstack removeLastObject];
                    if ([dep intValue] > 6) continue;
                    [views addObject:cur];
                    [depths addObject:dep];
                    NSArray *subs = cur.subviews;
                    for (NSInteger i = (NSInteger)subs.count - 1; i >= 0; i--) {
                        [stack addObject:subs[i]];
                        [dstack addObject:@([dep intValue] + 1)];
                    }
                }
                for (NSUInteger idx = 0; idx < views.count; idx++) {
                    UIView *v = views[idx];
                    int dep = [depths[idx] intValue];
                    NSMutableString *indent = [NSMutableString string];
                    for (int k = 0; k < dep; k++) [indent appendString:@"  "];
                    CGRect wf = CGRectZero;
                    @try { wf = [v convertRect:v.bounds toView:nil]; } @catch (NSException *e) {}
                    NSMutableString *body = [NSMutableString stringWithFormat:@"%@%@ %@ ẩn=%d alpha=%.2f", indent, NSStringFromClass([v class]), NSStringFromCGRect(wf), (int)v.hidden, v.alpha];
                    if (v.gestureRecognizers.count) {
                        NSMutableArray *grs = [NSMutableArray array];
                        for (UIGestureRecognizer *g in v.gestureRecognizers) [grs addObject:NSStringFromClass([g class])];
                        [body appendFormat:@" | cử chỉ: %@", [grs componentsJoinedByString:@","]];
                    }
                    if ([v isKindOfClass:[UILabel class]]) {
                        NSString *tx = ((UILabel *)v).text;
                        if (tx.length && tx.length <= 40) [body appendFormat:@" chữ='%@'", tx];
                    }
                    ZUSLog(@"pháp chứng 1.4.49 (%@): %@", whenLabel, body);
                }
            }
        }
    } @catch (NSException *e) {
        ZUSLog(@"pháp chứng 1.4.49 (%@): dump lỗi (%@)", whenLabel, e.name);
    }
}

// ĐÓNG MENU ZDS: ưu tiên bắn target/action
// của cử chỉ chạm gắn trên chính ZDSOverlay
// hoặc trên view con nền (view con trực tiếp
// phủ >= 90% diện tích overlay) — đọc bằng
// đúng đường bóc targets của pháp chứng
// 1.4.44; không đường nào đọc được thì gỡ
// thẳng overlay khỏi cửa sổ. Đường nào cũng
// ghi log.
static void ZUSListMenuDismiss(UIWindow *win) {
    UIView *overlay = ZUSListFindZDSOverlay(win);
    if (!overlay) {
        ZUSLog(@"mờ danh sách: đóng menu — ZDSOverlay đã biến mất, không cần đóng");
        return;
    }
    NSMutableArray *hosts = [NSMutableArray arrayWithObject:overlay];
    for (UIView *s in overlay.subviews) {
        if (s.bounds.size.width * s.bounds.size.height >= 0.9 * overlay.bounds.size.width * overlay.bounds.size.height)
            [hosts addObject:s];
    }
    for (UIView *host in hosts) {
        for (UIGestureRecognizer *gr in host.gestureRecognizers) {
            if (![gr isKindOfClass:[UITapGestureRecognizer class]]) continue;
            NSArray *wraps = nil;
            @try { wraps = [gr valueForKey:@"targets"]; } @catch (NSException *e) {}
            if (![wraps isKindOfClass:[NSArray class]]) continue;
            for (id w in wraps) {
                id tgt = nil;
                SEL act = NULL;
                if (!ZUSListWrapperTargetAction(w, &tgt, &act) || !tgt || !act) continue;
                @try {
                    ((void (*)(id, SEL, id))objc_msgSend)(tgt, act, gr);
                    ZUSLog(@"mờ danh sách: đóng menu — đã bắn %@ -> %@ của cử chỉ chạm nền", NSStringFromClass([tgt class]), NSStringFromSelector(act));
                    return;
                } @catch (NSException *e) {}
            }
        }
    }
    [overlay removeFromSuperview];
    ZUSLog(@"mờ danh sách: đóng menu — không có cử chỉ chạm nền đọc được, gỡ thẳng ZDSOverlay khỏi cửa sổ");
}

// TAY CHẠM của dòng menu do ZUS chèn: (i)
// ghi chỉ định theo đúng đường bảng ZUS;
// (ii) áp/gỡ mờ ngay trên các ô đang hiện;
// (iii) đóng menu và dọn ngữ cảnh đã bắt.
static void ZUSListMenuToggleTapHandler(UIGestureRecognizer *gr) {
    @try {
        UIView *row = gr.view;
        NSString *tid = row.accessibilityIdentifier.length ? row.accessibilityIdentifier : gListMenuCapThreadID;
        NSString *uid = gListMenuCapUID;
        BOOL group = gListMenuCapGroup;
        if (!tid.length) {
            ZUSLog(@"mờ danh sách: chạm mục menu — không rõ đoạn, bỏ qua");
            return;
        }
        if (![tid isEqualToString:gListMenuCapThreadID]) { uid = nil; group = NO; }
        BOOL was = ZUSListRowDesignated(tid, uid);
        BOOL on = !was;
        // (i) Ghi chỉ định — đúng đường bảng,
        // qua hàm dùng chung
        // ZUSListWriteDesignation (1.4.48
        // tách nguyên văn bước này ra để tay
        // chạm nút nổi dùng cùng một đường).
        ZUSListWriteDesignation(tid, uid, group, on);
        ZUSLog(@"mờ danh sách: đã %@ đoạn %@ — áp ngay trên danh sách", on ? @"chỉ định mờ" : @"bỏ mờ", tid);
        // (ii) Áp/gỡ mờ NGAY: leo từ ô đã bắt
        // lên UICollectionView chứa nó, chạy
        // thân áp lên mọi ô đang hiện (ô đã
        // bắt chạy trước); leo hụt thì ngã về
        // đường làm mới sẵn có.
        BOOL refreshed = NO;
        UIView *cell = gListMenuCapCell;
        if (cell) {
            ZUSListBlurLayoutApply(cell);
            for (UIView *p = cell.superview; p; p = p.superview) {
                if ([p isKindOfClass:[UICollectionView class]]) {
                    for (UIView *vc in ((UICollectionView *)p).visibleCells) ZUSListBlurLayoutApply(vc);
                    refreshed = YES;
                    break;
                }
            }
        }
        if (!refreshed) ZUSListMenuRefreshVisible();
        // (iii) Đóng menu + dọn ngữ cảnh.
        UIWindow *win = row.window ?: (gListMenuCapCell ? gListMenuCapCell.window : ZUSKeyWindow());
        ZUSListMenuDismiss(win);
        gListMenuCapCell = nil;
        gListMenuCapThreadID = nil;
        gListMenuCapUID = nil;
        gListMenuCapGroup = NO;
        gListMenuInjectOK = NO;
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: chạm mục menu — lỗi (%@)", e.name);
    }
}

// ----- 1.4.48 (B): LỚP MỜ DẠNG ẢNH CHỤP
// LÀM MỜ — khoá liên kết + hàm gỡ dùng
// chung -----
// Lớp mờ dạng ảnh (khối helpers ngay trước
// thân áp) là một UIImageView nằm CẠNH
// nhãn xem trước trong cùng superview; nó
// giữ hai liên kết yếu về phía nhãn nguồn:
// nhãn (để gỡ mờ thì trả hidden = NO, và
// để gia cố biết nhãn nào cần bám khung)
// và chữ đã chụp (để biết khi nào phải
// chụp lại). Hàm gỡ bên dưới là đường gỡ
// DUY NHẤT của cả hai dạng lớp mờ (ảnh +
// kính dự phòng): gỡ view mang tag
// 0x5A55424C khỏi ô, và nếu nó là dạng ảnh
// thì trả nhãn nguồn về hiện trước khi gỡ.
static char kZUSListBlurLabelKey;
static char kZUSListBlurTextKey;
static void ZUSListRemoveBlurOverlays(UIView *cell) {
    UIView *old = nil;
    while ((old = [cell viewWithTag:0x5A55424C])) {
        id src = objc_getAssociatedObject(old, &kZUSListBlurLabelKey);
        if ([src isKindOfClass:[UILabel class]]) ((UILabel *)src).hidden = NO;
        [old removeFromSuperview];
    }
}

// (C) LOG KHÂU VẼ: gọi ngay sau khi lớp mờ
// thật được gắn vào nhãn xem trước trong
// thân áp — ghi view đích (lớp, khung
// trong ô, khung trong cửa sổ) và lớp mờ
// thật (superview, khung, hiệu ứng), rồi
// hẹn MỘT lần kiểm lại ở +0.5 giây trên
// hàng chờ chính: tra lại lớp mờ bằng
// đúng tag 0x5A55424C mà khâu áp dùng,
// xem nó còn nằm trong cây của ô không.
// Mỗi khoá đoạn một lần, tối đa 6
// dòng/phiên. Chỉ ghi log — khâu áp mờ
// không đổi một dòng. 1.4.48: tham số lớp
// mờ nới thành UIView* vì nay lớp mờ có
// hai dạng (ảnh chụp làm mờ / kính dự
// phòng); mô tả hiệu ứng đọc theo dạng.
static NSMutableSet *gListApplySeenSet = nil;
static int gListApplyCount = 0;
static void ZUSListLogApplyStep(UIView *cell, UILabel *preview, UIView *ov, NSString *threadid, NSString *uid) {
    NSString *key = threadid.length ? threadid : (uid.length ? uid : @"(không mã)");
    if (!gListApplySeenSet) gListApplySeenSet = [NSMutableSet set];
    if ([gListApplySeenSet containsObject:key] || gListApplyCount >= 6) return;
    [gListApplySeenSet addObject:key];
    gListApplyCount++;
    @try {
        CGRect inCell = [preview convertRect:preview.bounds toView:cell];
        CGRect inWin = [preview convertRect:preview.bounds toView:nil];
        NSString *effDesc = @"(không)";
        if ([ov isKindOfClass:[UIVisualEffectView class]]) {
            id ef = ((UIVisualEffectView *)ov).effect;
            effDesc = ef ? NSStringFromClass([ef class]) : @"(không)";
        } else if ([ov isKindOfClass:[UIImageView class]]) {
            effDesc = @"ảnh chụp làm mờ";
        }
        ZUSLog(@"mờ danh sách: khâu vẽ — threadid=%@, view đích lớp %@, khung trong ô %@, khung trong cửa sổ %@, lớp mờ: superview=%@, khung %@, hiệu ứng=%@",
               threadid.length ? threadid : @"(chưa rõ)",
               NSStringFromClass([preview class]),
               NSStringFromCGRect(inCell),
               NSStringFromCGRect(inWin),
               ov.superview ? NSStringFromClass([ov.superview class]) : @"(chưa gắn)",
               NSStringFromCGRect(ov.frame),
               effDesc);
    } @catch (NSException *e) {
        ZUSLog(@"mờ danh sách: khâu vẽ — ghi log lỗi (%@)", e.name);
    }
    NSString *tidLog = threadid.length ? threadid : key;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIView *still = [cell viewWithTag:0x5A55424C];
        ZUSLog(@"mờ danh sách: khâu vẽ +0.5s — threadid=%@, lớp mờ còn=%d, khung %@, superview=%@",
               tidLog,
               still ? 1 : 0,
               still ? NSStringFromCGRect(still.frame) : @"(không)",
               still.superview ? NSStringFromClass([still.superview class]) : @"(không)");
    });
}

// ----- 1.4.46 (B): GIA CỐ KHÂU VẼ — khâu áp
// bên dưới giữ nguyên từng dòng, chỉ THÊM
// hai nhịp gia cố sau mỗi lần áp (đường áp
// THÊM lẫn đường áp GIỮ): khâu áp gắn lớp
// mờ theo bounds của nhãn TẠI LÚC áp — nhãn
// lúc đó có thể chưa có khung cuối (bounds
// {0,0} hoặc khung cũ) nên lớp mờ sinh ra
// sai khung, và điểm áp trả về sớm khi lớp
// mờ đã tồn tại khiến nó nằm im mãi. Hai
// nhịp ở +0.1 và +0.5 giây trên hàng chờ
// chính bám đúng ô + nhãn đã bắt ở điểm áp
// (giữ weak — phân giải lại theo ô không
// khả thi vì khâu chọn nhãn cần cả mô hình
// của ô), đọc lại bounds HIỆN TẠI của
// nhãn, đặt lại khung lớp mờ =
// CGRectInset(bounds, -4, -2) và đưa lớp
// mờ lên TRƯỚC NHẤT trong các view con của
// nhãn. Giá trị clipsToBounds của nhãn chỉ
// được GHI LOG, không hề đổi.
// 1.4.48 (B): lớp mờ dạng ẢNH không nằm
// trong nhãn mà nằm cạnh nhãn trong cùng
// superview — nhịp gia cố cho dạng đó bám
// khung hiện tại của nhãn (đặt lại khung
// của ảnh = khung của nhãn trong
// superview, đưa ảnh lên ngay trên nhãn)
// và chỉ chụp lại khi cỡ bounds hoặc chữ
// của nhãn đã đổi (qua hàm làm mới ảnh
// ngay trước thân áp).
static void ZUSListRefreshSnapshotOverlay(UIImageView *ov, UILabel *label); // khai báo trước (định nghĩa ở khối helpers ảnh mờ ngay trước thân áp)
static int gListReinforceLog = 0;
static void ZUSListReinforcePass(__weak UIView *cell, __weak UILabel *preview, NSString *threadid) {
    UIView *sCell = cell;
    UILabel *sPrev = preview;
    if (!sCell || !sPrev) return;
    @try {
        UIView *ov = [sPrev viewWithTag:0x5A55424C];
        if (!ov) ov = [sCell viewWithTag:0x5A55424C];
        if (!ov) {
            if (gListReinforceLog < 6) {
                gListReinforceLog++;
                ZUSLog(@"mờ danh sách: gia cố vẽ — threadid=%@, lớp mờ ĐÃ MẤT (không còn trong nhãn lẫn ô)", threadid.length ? threadid : @"(chưa rõ)");
            }
            return;
        }
        BOOL inLabel = (ov.superview == sPrev);
        if (inLabel) {
            ov.frame = CGRectInset(sPrev.bounds, -4, -2);
            [sPrev bringSubviewToFront:ov];
        } else if ([ov isKindOfClass:[UIImageView class]] && sPrev.superview && ov.superview == sPrev.superview) {
            // 1.4.48 (B): dạng ảnh chụp — bám
            // khung hiện tại của nhãn, chụp
            // lại khi cỡ/chữ đã đổi.
            ZUSListRefreshSnapshotOverlay((UIImageView *)ov, sPrev);
        }
        if (gListReinforceLog < 6) {
            gListReinforceLog++;
            ZUSLog(@"mờ danh sách: gia cố vẽ — threadid=%@, khung nhãn hiện tại %@, khung lớp mờ %@, clipsToBounds của nhãn=%d, lớp mờ nằm trong nhãn=%d",
                   threadid.length ? threadid : @"(chưa rõ)",
                   NSStringFromCGRect(sPrev.bounds),
                   NSStringFromCGRect(ov.frame),
                   (int)sPrev.clipsToBounds, (int)inLabel);
        }
    } @catch (NSException *e) {}
}

static void ZUSListScheduleReinforce(UIView *cell, UILabel *preview, NSString *threadid, BOOL fromKeep) {
    if (!cell || !preview) return;
    static NSTimeInterval gListReinforceLastKeep = 0;
    if (fromKeep) {
        // Đường áp GIỮ nổ ở mọi lần xếp bố
        // cục của ô đã chỉ định — cách nhau
        // tối thiểu 1 giây mới hẹn thêm, kẻo
        // lướt danh sách sinh lũ nhịp hẹn.
        NSTimeInterval now = [NSDate timeIntervalSinceReferenceDate];
        if (now - gListReinforceLastKeep < 1.0) return;
        gListReinforceLastKeep = now;
    }
    __weak UIView *wCell = cell;
    __weak UILabel *wPrev = preview;
    NSString *tid = threadid.length ? threadid : @"";
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        ZUSListReinforcePass(wCell, wPrev, tid);
    });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        ZUSListReinforcePass(wCell, wPrev, tid);
    });
}

// 1.4.47: đọc một biến đối tượng của
// InboxListItem theo tên, trả về khi nó là
// UIView (đúng khuôn đọc ivar phòng thủ sẵn
// có: kiểm mã hoá '@' trước, object_getIvar
// trong @try) — khâu chọn nhãn xem trước
// dùng để với tới vùng phụ đề của item.
static UIView *ZUSListObjectIvarAsView(__unsafe_unretained id obj, const char *name) {
    if (!obj || !name) return nil;
    Ivar iv = class_getInstanceVariable([obj class], name);
    if (!iv) return nil;
    const char *enc = ivar_getTypeEncoding(iv);
    if (!enc || enc[0] != '@') return nil;
    id v = nil;
    @try { v = object_getIvar(obj, iv); } @catch (NSException *e) {}
    return [v isKindOfClass:[UIView class]] ? (UIView *)v : nil;
}

// 1.4.47: nhãn UILabel RỘNG NHẤT trong cây
// con của một view (gồm chính nó) — ngăn
// xếp tường minh như các bản dump; bằng
// bề rộng thì giữ bản gặp trước.
static UILabel *ZUSListWidestLabelInView(UIView *root) {
    if (!root) return nil;
    UILabel *best = nil;
    CGFloat bestW = -1;
    NSMutableArray *stack = [NSMutableArray arrayWithObject:root];
    while (stack.count) {
        UIView *cur = stack.lastObject;
        [stack removeLastObject];
        if ([cur isKindOfClass:[UILabel class]] && cur.bounds.size.width > bestW) {
            best = (UILabel *)cur;
            bestW = cur.bounds.size.width;
        }
        for (UIView *s in cur.subviews) [stack addObject:s];
    }
    return best;
}

// ----- 1.4.48 (B): CHỤP + LÀM MỜ ẢNH CỦA
// NHÃN XEM TRƯỚC -----
// Anh chê dạng cũ "kỳ": một miếng kính mờ
// hình chữ nhật cứng (UIVisualEffectView
// nới bounds −4/−2) dán trong nhãn, to hơn
// dòng chữ. Dạng mới: chụp chính dòng chữ
// của nhãn thành ảnh (vẽ layer của nhãn ở
// tỉ lệ màn hình), làm mờ gaussian bán
// kính ≈7 bằng CoreImage (kẹp mép bằng
// CIAffineClamp trước để mép không rò
// sáng), rồi đặt ảnh đó trong một
// UIImageView NGAY TRÊN nhãn, đúng khung
// của nhãn trong superview, đồng thời ẩn
// nhãn thật — nhìn như chính chữ bị mờ,
// mép mềm tự nhiên. Makefile của tweak
// không link CoreImage nên các lớp CI*
// được tra động bằng NSClassFromString +
// objc_msgSend; CIContext dùng chung một
// bản tĩnh cho cả phiên. Mọi mắt xích
// (chụp, tra lớp, lọc, tạo ảnh) hỏng ở đâu
// thì trả nil ở đó và thân áp ngã về dạng
// kính cũ (giữ nguyên làm dự phòng).
static UIImage *ZUSListBlurredSnapshotOfLabel(UILabel *label) {
    if (!label || CGRectIsEmpty(label.bounds)) return nil;
    @try {
        BOOL wasHidden = label.hidden;
        if (wasHidden) label.hidden = NO;
        CGFloat scale = label.window.screen.scale;
        if (scale < 1) scale = [UIScreen mainScreen].scale;
        UIGraphicsImageRendererFormat *fmt = [UIGraphicsImageRendererFormat defaultFormat];
        fmt.scale = scale;
        fmt.opaque = NO;
        UIGraphicsImageRenderer *renderer = [[UIGraphicsImageRenderer alloc] initWithSize:label.bounds.size format:fmt];
        UIImage *src = [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
            [label.layer renderInContext:ctx.CGContext];
        }];
        if (wasHidden) label.hidden = YES;
        if (!src || !src.CGImage) return nil;
        Class ciImageCls = NSClassFromString(@"CIImage");
        Class ciFilterCls = NSClassFromString(@"CIFilter");
        Class ciContextCls = NSClassFromString(@"CIContext");
        if (!ciImageCls || !ciFilterCls || !ciContextCls) return nil;
        id ci = ((id (*)(id, SEL, CGImageRef))objc_msgSend)(ciImageCls, sel_registerName("imageWithCGImage:"), src.CGImage);
        if (!ci) return nil;
        id clamp = ((id (*)(id, SEL, id))objc_msgSend)(ciFilterCls, sel_registerName("filterWithName:"), @"CIAffineClamp");
        if (!clamp) return nil;
        ((void (*)(id, SEL, id, id))objc_msgSend)(clamp, sel_registerName("setValue:forKey:"), ci, @"inputImage");
        ((void (*)(id, SEL, id, id))objc_msgSend)(clamp, sel_registerName("setValue:forKey:"), [NSValue valueWithCGAffineTransform:CGAffineTransformIdentity], @"inputTransform");
        id clamped = ((id (*)(id, SEL))objc_msgSend)(clamp, sel_registerName("outputImage"));
        if (!clamped) return nil;
        id blur = ((id (*)(id, SEL, id))objc_msgSend)(ciFilterCls, sel_registerName("filterWithName:"), @"CIGaussianBlur");
        if (!blur) return nil;
        ((void (*)(id, SEL, id, id))objc_msgSend)(blur, sel_registerName("setValue:forKey:"), clamped, @"inputImage");
        ((void (*)(id, SEL, id, id))objc_msgSend)(blur, sel_registerName("setValue:forKey:"), @7.0, @"inputRadius");
        id outImg = ((id (*)(id, SEL))objc_msgSend)(blur, sel_registerName("outputImage"));
        if (!outImg) return nil;
        static id gListCIContext = nil;
        static dispatch_once_t gListCIOnce;
        dispatch_once(&gListCIOnce, ^{
            gListCIContext = ((id (*)(id, SEL, id))objc_msgSend)(ciContextCls, sel_registerName("contextWithOptions:"), nil);
        });
        if (!gListCIContext) return nil;
        CGRect extent = CGRectMake(0, 0, CGImageGetWidth(src.CGImage), CGImageGetHeight(src.CGImage));
        CGImageRef cg = ((CGImageRef (*)(id, SEL, id, CGRect))objc_msgSend)(gListCIContext, sel_registerName("createCGImage:fromRect:"), outImg, extent);
        if (!cg) return nil;
        UIImage *result = [UIImage imageWithCGImage:cg scale:scale orientation:UIImageOrientationUp];
        CGImageRelease(cg);
        return result;
    } @catch (NSException *e) {
        return nil;
    }
}

// Làm mới một lớp mờ dạng ảnh theo nhãn
// nguồn HIỆN TẠI: đặt lại khung = khung
// của nhãn trong superview, đưa ảnh lên
// ngay trên nhãn; CHỈ chụp lại khi cỡ
// bounds của nhãn hoặc chữ của nhãn đã
// đổi so với lần chụp trước (chữ đã chụp
// giữ ở liên kết của chính view ảnh) —
// nhờ vậy ô bị tái dùng cho đoạn khác
// cũng tự chụp lại đúng chữ mới.
static void ZUSListRefreshSnapshotOverlay(UIImageView *ov, UILabel *label) {
    if (!ov || !label) return;
    @try {
        NSString *curText = label.text.length ? label.text : label.attributedText.string;
        NSString *oldText = objc_getAssociatedObject(ov, &kZUSListBlurTextKey);
        BOOL sizeChanged = !CGSizeEqualToSize(ov.frame.size, label.bounds.size);
        if (sizeChanged || ![(curText ?: @"") isEqualToString:(oldText ?: @"")]) {
            UIImage *img = ZUSListBlurredSnapshotOfLabel(label);
            if (img) {
                ov.image = img;
                objc_setAssociatedObject(ov, &kZUSListBlurTextKey, curText ?: @"", OBJC_ASSOCIATION_COPY_NONATOMIC);
            }
        }
        ov.frame = label.frame;
        if (label.superview && ov.superview == label.superview)
            [label.superview insertSubview:ov aboveSubview:label];
    } @catch (NSException *e) {}
}

static void (*gListBlurOrigLayout)(id, SEL) = NULL;
// 1.4.37: thân áp mờ tách thành hàm ÁP dùng chung —
// ba lớp ô cần ba móc riêng, mỗi móc giữ orig riêng
// của lớp mình rồi cùng chảy vào thân này. Thân áp
// mờ giữ nguyên từng dòng so với bản cũ.
static void ZUSListBlurLayoutApply(__unsafe_unretained id rcv) {
    // 1.4.44: pháp chứng mờ danh sách — đọc tay cầm cử chỉ,
    // gắn quan sát viên ấn giữ, chụp nền cửa sổ (chỉ ghi log
    // + quan sát; hành vi áp mờ bên dưới không đổi một dòng).
    ZUSListGestureIntrospect(rcv);
    ZUSListLongPressObserverAttach(rcv);
    ZUSListBaselineCapture(rcv);
    if (!gEnabled || !gBlurPrivate) {
        // 1.4.48: gỡ qua hàm dùng chung — lớp
        // mờ dạng ảnh phải trả nhãn nguồn về
        // hiện khi gỡ, không chỉ rời cây.
        ZUSListRemoveBlurOverlays((UIView *)rcv);
        return;
    }
    @try {
        UIView *cell = (UIView *)rcv;
        id model = ZUSListModelOfCell(rcv);
        NSString *uid = ZUSListUidOfModel(model);
        NSString *threadid = ZUSListThreadIDOfModel(model);
        NSString *keyLog = uid.length ? uid : threadid;
        if (!keyLog.length) {
            ZUSListLogDecision(threadid, uid, NO, NO, @"thiếu uid lẫn threadid");
            ZUSListRemoveBlurOverlays(cell);
            return;
        }
        // 1.4.34: chỉ định nhận cả hai sổ như trong đoạn chat —
        // sổ uid người chỉ định (đoạn 1-1) HOẶC cờ blurchat
        // theo đoạn (nhóm) trong kho perChat.
        // 1.4.39: hai khoá đi RIÊNG — threadid (đọc
        // thẳng từ mô hình) đối cờ blurchat theo
        // đoạn, uid đối sổ uid; khoá uid vẫn đối
        // thêm blurchat như bản trước cho các mô
        // hình mà lưới khoá trả về mã đoạn.
        BOOL desig = (uid.length && [gBlurUidSet containsObject:uid]) ||
                     (uid.length && ZUSPerChatBool(uid, @"blurchat")) ||
                     (threadid.length && ZUSPerChatBool(threadid, @"blurchat"));
        // 1.4.44: ghi quyết định mờ của ô này với đúng các đầu vào vừa tra.
        ZUSListLogDecision(threadid, uid,
                           (threadid.length && ZUSPerChatBool(threadid, @"blurchat")),
                           (uid.length && [gBlurUidSet containsObject:uid]),
                           desig ? @"sẽ phủ mờ" : @"không chỉ định");
        if (!desig) {
            ZUSListRemoveBlurOverlays(cell);
            if (gListBlurSkipLog < 10) {
                gListBlurSkipLog++;
                ZUSLog(@"mờ danh sách: ô %@ — không được chỉ định, bỏ qua (lần %d)", keyLog, gListBlurSkipLog);
            }
            return;
        }
        // 1.4.46 (B): lớp mờ đã có sẵn (đường
        // áp GIỮ) — quyết định giữ nguyên y
        // hệt, chỉ hẹn thêm hai nhịp gia cố
        // khung cho lớp mờ trước khi trả về,
        // phòng khi nó sinh ra lúc nhãn chưa
        // có khung cuối. 1.4.48 (B): nhãn đích
        // của nhịp gia cố lấy theo dạng lớp
        // mờ — dạng kính thì là chính
        // superview của nó (nhãn chứa nó);
        // dạng ảnh thì là nhãn nguồn giữ ở
        // liên kết của view ảnh.
        UIView *keptOv = [cell viewWithTag:0x5A55424C];
        if (keptOv) {
            UILabel *kp = nil;
            if ([keptOv.superview isKindOfClass:[UILabel class]]) kp = (UILabel *)keptOv.superview;
            else {
                id assoc = objc_getAssociatedObject(keptOv, &kZUSListBlurLabelKey);
                if ([assoc isKindOfClass:[UILabel class]]) kp = (UILabel *)assoc;
            }
            if (kp) ZUSListScheduleReinforce(cell, kp, threadid, YES);
            return;
        }
        // Nhãn tên: nhãn có chữ trùng tên mô hình; chưa có tên
        // thì lấy nhãn nằm cao nhất. Nhãn xem trước: chọn ở
        // khối 1.4.47 ngay bên dưới (vùng phụ đề trước, dự
        // phòng hình học sau) — không còn vòng chữ-dài-nhất.
        NSString *name = ZUSListNameOfModel(model);
        NSMutableArray *labels = [NSMutableArray array];
        NSMutableArray *stack = [NSMutableArray arrayWithObject:cell];
        while (stack.count) {
            UIView *cur = stack.lastObject;
            [stack removeLastObject];
            if ([cur isKindOfClass:[UILabel class]]) [labels addObject:cur];
            for (UIView *s in cur.subviews) [stack addObject:s];
        }
        UILabel *nameLabel = nil;
        CGFloat topY = 1e9;
        for (UILabel *lb in labels) {
            if (!lb.text.length) continue;
            BOOL inAvatar = NO;
            for (UIView *p = lb.superview; p && p != cell; p = p.superview) {
                if ([NSStringFromClass([p class]) rangeOfString:@"Avatar"].location != NSNotFound) { inAvatar = YES; break; }
            }
            if (inAvatar) continue;
            if (name.length && [lb.text isEqualToString:name]) { nameLabel = lb; break; }
            CGFloat y = 0;
            @try { y = [lb convertRect:lb.bounds toView:cell].origin.y; } @catch (NSException *e) {}
            if (!nameLabel && y < topY) { topY = y; nameLabel = lb; }
        }
        // 1.4.47: CHỌN NHÃN XEM TRƯỚC — bản cũ
        // lấy "nhãn còn lại có chữ dài nhất":
        // log 1.4.46 cho thấy nhãn trúng là
        // nhãn GIỜ (khung {{342, 21}, {32,
        // 14}} — nhãn 32x14 ở mép phải của
        // dòng) vì nhãn xem trước thật không
        // thắng nổi vòng chữ-dài-nhất (chữ
        // của nó có thể nằm ở attributedText
        // nên độ dài chữ thường bằng 0). Nay
        // hai đường theo thứ tự: (1) VÙNG PHỤ
        // ĐỀ của InboxListItem — biến
        // _subtitleView, hụt thì _middleBottom
        // (đọc phòng thủ qua ivar), lấy nhãn
        // rộng nhất trong cây con của vùng
        // đó; (2) DỰ PHÒNG HÌNH HỌC — nhãn
        // rộng nhất có bề rộng >= 120, nằm ở
        // nửa dưới của ô, và KHÔNG bắt đầu
        // trong vùng đuôi (x >= bề ngang ô
        // trừ 70 — đúng chỗ nhãn giờ đứng).
        // Đường (1) thắng khi cả hai cùng có
        // kết quả.
        UILabel *preview = nil;
        UIView *itemView = ZUSListItemViewOfCell(cell);
        if (itemView) {
            UIView *subArea = ZUSListObjectIvarAsView(itemView, "_subtitleView");
            if (!subArea) subArea = ZUSListObjectIvarAsView(itemView, "_middleBottom");
            if (subArea) preview = ZUSListWidestLabelInView(subArea);
        }
        if (!preview) {
            CGFloat cellW = cell.bounds.size.width;
            CGFloat cellH = cell.bounds.size.height;
            CGFloat bestW = 0;
            for (UILabel *lb in labels) {
                if (lb == nameLabel) continue;
                CGRect lf = CGRectZero;
                @try { lf = [lb convertRect:lb.bounds toView:cell]; } @catch (NSException *e) {}
                if (lf.size.width < 120) continue;
                if (CGRectGetMidY(lf) <= cellH * 0.5) continue;
                if (lf.origin.x >= cellW - 70) continue;
                if (lf.size.width > bestW) { bestW = lf.size.width; preview = lb; }
            }
        }
        if (!preview) {
            if (gListBlurDecisionLog < 10) {
                gListBlurDecisionLog++;
                ZUSLog(@"mờ danh sách: ô uid %@ ĐÃ chỉ định nhưng chưa tìm thấy nhãn xem trước (lần %d)", keyLog, gListBlurDecisionLog);
            }
            return;
        }
        // 1.4.48 (B): dựng lớp mờ — ƯU TIÊN
        // dạng ẢNH CHỤP LÀM MỜ: chụp chính
        // chữ của nhãn, làm mờ gaussian, đặt
        // ảnh ngay trên nhãn trong cùng
        // superview (đúng khung của nhãn) và
        // ẩn nhãn thật — nhìn như chữ bị mờ
        // thật, mép mềm. Chuỗi chụp/lọc hỏng
        // ở bất kỳ mắt nào thì ngã về dạng
        // KÍNH cũ (miếng UIVisualEffectView
        // trong nhãn, giữ nguyên làm dự
        // phòng). Cả hai dạng cùng mang tag
        // 0x5A55424C nên khâu kiểm lại +0.5
        // giây và hai nhịp gia cố giữ nguyên.
        UIView *ov = nil;
        BOOL snapOK = NO;
        UIImage *snap = ZUSListBlurredSnapshotOfLabel(preview);
        if (snap && preview.superview) {
            UIImageView *iv = [[UIImageView alloc] initWithImage:snap];
            iv.tag = 0x5A55424C;
            iv.frame = preview.frame;
            iv.userInteractionEnabled = NO;
            objc_setAssociatedObject(iv, &kZUSListBlurLabelKey, preview, OBJC_ASSOCIATION_ASSIGN);
            NSString *pvT = preview.text.length ? preview.text : preview.attributedText.string;
            objc_setAssociatedObject(iv, &kZUSListBlurTextKey, pvT ?: @"", OBJC_ASSOCIATION_COPY_NONATOMIC);
            [preview.superview insertSubview:iv aboveSubview:preview];
            preview.hidden = YES;
            ov = iv;
            snapOK = YES;
        }
        if (!ov) {
            UIVisualEffectView *ev = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleRegular]];
            ev.tag = 0x5A55424C;
            ev.frame = CGRectInset(preview.bounds, -4, -2);
            ev.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
            CGFloat cr = preview.layer.cornerRadius;
            ev.layer.cornerRadius = cr > 0 ? cr : 14;
            ev.layer.masksToBounds = YES;
            ev.contentView.backgroundColor = [UIColor colorWithWhite:0.5 alpha:0.35];
            ev.userInteractionEnabled = NO;
            [preview addSubview:ev];
            ov = ev;
        }
        if (gListBlurDecisionLog < 10) {
            gListBlurDecisionLog++;
            // 1.4.47: kèm 12 ký tự đầu + lớp của
            // nhãn đích — log máy thật chứng
            // minh lớp mờ đáp đúng nhãn xem
            // trước chứ không phải nhãn giờ.
            // 1.4.48: kèm kiểu lớp mờ vừa dựng.
            NSString *pvText = preview.text.length ? preview.text : preview.attributedText.string;
            ZUSLog(@"mờ danh sách: ô uid %@ — PHỦ MỜ nhãn xem trước, nhãn đích '%@' lớp %@ khung %@ trong ô (lần %d), kiểu=%@",
                   keyLog,
                   pvText.length > 12 ? [[pvText substringToIndex:12] stringByAppendingString:@"…"] : (pvText ?: @""),
                   NSStringFromClass([preview class]),
                   NSStringFromCGRect([preview convertRect:preview.bounds toView:cell]),
                   gListBlurDecisionLog,
                   snapOK ? @"ảnh mờ" : @"kính (dự phòng)");
        }
        // 1.4.45: log khâu vẽ — ghi view đích + lớp mờ
        // thật vừa gắn, hẹn kiểm lại sau 0.5 giây (chỉ
        // ghi log; khâu áp mờ không đổi một dòng).
        ZUSListLogApplyStep(cell, preview, ov, threadid, uid);
        // 1.4.46 (B): hẹn hai nhịp gia cố khung
        // cho lớp mờ vừa gắn — đọc lại bounds
        // hiện tại của nhãn ở +0.1/+0.5 giây
        // rồi đặt lại khung + đưa lên trước
        // nhất trong nhãn.
        ZUSListScheduleReinforce(cell, preview, threadid, NO);
    } @catch (NSException *e) {}
}

// 1.4.37: ba trampoline — mỗi lớp ô một orig riêng,
// gọi orig của lớp mình xong cùng chảy vào thân áp.
static void ZUSListBlurLayout(id rcv, SEL _cmd) {
    if (gListBlurOrigLayout) gListBlurOrigLayout(rcv, _cmd);
    ZUSListBlurLayoutApply(rcv);
}
static void (*gListBlurOrigLayout2)(id, SEL) = NULL;
static void ZUSListBlurLayout2(id rcv, SEL _cmd) {
    if (gListBlurOrigLayout2) gListBlurOrigLayout2(rcv, _cmd);
    ZUSListBlurLayoutApply(rcv);
}
static void (*gListBlurOrigLayout3)(id, SEL) = NULL;
static void ZUSListBlurLayout3(id rcv, SEL _cmd) {
    if (gListBlurOrigLayout3) gListBlurOrigLayout3(rcv, _cmd);
    ZUSListBlurLayoutApply(rcv);
}

// 1.4.37: gắn móc layoutSubviews cho TỪNG lớp ô —
// kiểm tra hình dạng từng lớp (phải đúng
// "v16@0:8"), lớp nào lạ thì ghi log bỏ qua lớp đó.
// Bản cũ chỉ gắn khi đã có ô cho uid và chỉ gắn
// đúng một lớp thắng — log 1.4.36: không ô nào cho
// uid nên móc không bao giờ được gắn, 0 lớp phủ.
static NSMutableSet *gListHookedClasses = nil;
static void ZUSInstallListBlurHookForClass(NSString *cn, IMP imp, IMP *slot) {
    if (!gListHookedClasses) gListHookedClasses = [NSMutableSet set];
    if ([gListHookedClasses containsObject:cn]) return;
    [gListHookedClasses addObject:cn];
    Class cell = NSClassFromString(cn);
    if (!cell) {
        ZUSLog(@"mờ danh sách: không thấy lớp ô %@ để gắn móc layoutSubviews", cn);
        return;
    }
    SEL sel = @selector(layoutSubviews);
    Method m = class_getInstanceMethod(cell, sel);
    const char *enc = m ? method_getTypeEncoding(m) : NULL;
    if (!m || !enc || strcmp(enc, "v16@0:8") != 0) {
        ZUSLog(@"mờ danh sách: layoutSubviews của %@ có chữ ký lạ (%s) — bỏ qua cho an toàn", cn, enc ?: "?");
        return;
    }
    MSHookMessageEx(cell, sel, imp, slot);
    ZUSLog(@"mờ danh sách: đã gắn móc layoutSubviews lên %@ — ô của người chỉ định sẽ bị mờ nhãn xem trước", cn);
}

static void ZUSInstallListBlurHook(void) {
    if (gListBlurHooked) return;
    // Lớp ô chính (đường cũ, nếu có) + mọi lớp ô đã
    // thấy lúc dò — tối đa 3 lớp cho 3 trampoline.
    NSMutableArray *names = [NSMutableArray array];
    if (gListCellClassName) [names addObject:gListCellClassName];
    for (NSString *cn in gListCellClassNames) if (![names containsObject:cn]) [names addObject:cn];
    if (!names.count) return;
    IMP imps[3] = { (IMP)ZUSListBlurLayout, (IMP)ZUSListBlurLayout2, (IMP)ZUSListBlurLayout3 };
    IMP *slots[3] = { (IMP *)&gListBlurOrigLayout, (IMP *)&gListBlurOrigLayout2, (IMP *)&gListBlurOrigLayout3 };
    int idx = 0;
    for (NSString *cn in names) {
        if (idx >= 3) break;
        ZUSInstallListBlurHookForClass(cn, imps[idx], slots[idx]);
        idx++;
    }
    // 1.4.45: cùng điểm lắp móc này, gắn thêm móc
    // log-only _handleMenuGesture: cho các lớp ô
    // (tự kiểm tra hình dạng từng lớp, chỉ ghi log).
    ZUSInstallMenuGestureProbe();
    gListBlurHooked = YES;
}

static void ZUSListBlurAttempt(int n);
static void ZUSListBlurAttempt(int n) {
    dispatch_async(dispatch_get_main_queue(), ^{
        // 1.4.37: pass kia đã dò XONG thì dừng IM
        // LẶNG (chỉ lắp móc nếu còn thiếu) — bản
        // 1.4.36 một pass thành công còn pass kia
        // vẫn chạy hết 10 lần rồi in dòng "nằm im"
        // như thể tính năng chết, trong khi nó đang
        // chạy. Dòng kết thất bại từ nay chỉ in khi
        // cờ dò-xong vẫn CHƯA bật ở cuối pass.
        if (gListBlurDiscovered) {
            if (!gListBlurHooked) ZUSInstallListBlurHook();
            return;
        }
        ZUSListBlurDiscover();
        if (gListBlurDiscovered && !gListBlurHooked) ZUSInstallListBlurHook();
        if (!gListBlurDiscovered && n < 10) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
                ZUSListBlurAttempt(n + 1);
            });
        } else if (!gListBlurDiscovered) {
            ZUSLog(@"mờ danh sách: đã thử %d lần vẫn chưa dò xong ô danh sách — vòng này nằm im. Chuỗi VC lần dò cuối: %@", n, gListLastChain ?: @"(chưa ghi được chuỗi nào)");
        }
    });
}

static void ZUSInstallListBlur(void) {
    if (gListBlurStarted) return;
    gListBlurStarted = YES;
    if (!gListModelSels) {
        gListModelSels = @[@"inboxEntity", @"entity", @"model", @"item", @"representedObject", @"data"];
        gListIDSels = @[@"threadId", @"uid", @"fuid", @"userId", @"chatId", @"id"];
        gListNameSels = @[@"name", @"title", @"displayName"];
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        ZUSListBlurAttempt(1);
    });
}

// ----- 1.4.34: mục bật/tắt mờ ngay trong menu ấn giữ của
// danh sách đoạn chat (menu sẵn của Zalo có "Đánh dấu đã
// đọc") — chốt với anh 2026-12-04: chọn xong là mờ LIỀN,
// ấn giữ lại thì mục đổi thành "Bỏ làm mờ"; avatar + tên +
// giờ giữ rõ, chỉ mờ dòng xem trước.
//  (a) DÒ (một lần mỗi phiên, chỉ ghi log): liệt kê mọi
//      method của ContextMenuHelper có tên chứa
//      "ContextViewModels" kèm mã hoá kiểu.
//  (b) GẮN: móc các cửa ứng viên đạt kiểm tra hình dạng
//      lúc chạy — khuôn của cửa chat đã được Anonymous
//      chứng minh (parseToContextViewModels:chat: trả về
//      object, 2 tham số object; bài học #54: không đạt
//      hình dạng thì chỉ ghi log, không móc). Mục gắn
//      thêm là ContextMenuViewModel mang menuType riêng
//      99073; ngữ cảnh chat (ChatEntity / MessageTableItem)
//      bị bỏ qua — phần đó Anonymous lo; chỉ gắn khi
//      trích được mã đoạn theo đúng đường mô hình của
//      danh sách.
//  (c) CHẠM: cửa contextMenuView:didTapAtItemType: của
//      MenuButton (cùng cửa Anonymous dùng — hai móc
//      chuỗi qua orig, mỗi móc chỉ nhận menuType của
//      mình). Ghi chỉ định vào đúng hai sổ của làm mờ:
//      đoạn 1-1 → sổ uid ZUS_KEY_BLURUIDS; nhóm → cờ
//      @"blurchat" trong kho perChat (bỏ mờ thì dọn cả
//      hai sổ); nạp lại prefs rồi bắt các ô đang hiện
//      chạy lại layout để áp/gỡ mờ NGAY — không cần
//      thoát ra vào lại, không hỏi lại.
static NSInteger const ZUSListMenuType = 99073;
static BOOL gListMenuStarted = NO;
static BOOL gListMenuProbed = NO;
static int gListMenuInjectLog = 0;
static int gListMenuTapLog = 0;
static IMP gListMenuParseOrig[4] = {NULL, NULL, NULL, NULL};
static SEL gListMenuParseSels[4] = {NULL, NULL, NULL, NULL};
static int gListMenuParseCount = 0;
static void (*gListMenuOrigTap)(id, SEL, id, NSInteger) = NULL;
static void (*gListMenuOrigConfig)(id, SEL, id, id) = NULL;
static NSString *gListMenuPendingID = nil;
static BOOL gListMenuPendingGroup = NO;

static BOOL ZUSListMenuShapeOK(Method m) {
    // Khuôn cửa đã chứng minh (Anonymous, cửa chat): trả
    // về object, đúng 2 tham số đều object — mã hoá dạng
    // @NN@0:8@16@24 (tổng số có thể khác, chỉ xét ký tự
    // đầu của từng phần).
    if (!m) return NO;
    if (method_getNumberOfArguments(m) != 4) return NO;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != '@') return NO;
    char a3[8] = {0}, a4[8] = {0};
    method_getArgumentType(m, 2, a3, sizeof(a3));
    method_getArgumentType(m, 3, a4, sizeof(a4));
    return a3[0] == '@' && a4[0] == '@';
}

static BOOL ZUSListMenuTapShapeOK(Method m) {
    // contextMenuView:didTapAtItemType: — void, 2 tham
    // số thật (object, số nguyên): vNN@0:8@16q24.
    // 1.4.35: luật RIÊNG của cửa chạm. Bản 1.4.34 áp
    // nhầm khuôn cửa parse (đòi tổng 5 tham số kể cả
    // self/_cmd, và đọc tham số ở chỉ số 3/4) nên mã
    // hoá đúng chuẩn v32@0:8@16q24 — tổng 4 tham số,
    // tham số thật ở chỉ số 2/3 — bị loại oan, móc
    // chạm không bao giờ được gắn.
    if (!m) return NO;
    if (method_getNumberOfArguments(m) != 4) return NO;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != 'v') return NO;
    char a3[8] = {0}, a4[8] = {0};
    method_getArgumentType(m, 2, a3, sizeof(a3));
    method_getArgumentType(m, 3, a4, sizeof(a4));
    return a3[0] == '@' && (a4[0] == 'q' || a4[0] == 'l');
}

static BOOL ZUSListMenuConfigShapeOK(Method m) {
    // configCell:atIndexPath: — void, 2 tham số object.
    if (!m) return NO;
    if (method_getNumberOfArguments(m) != 4) return NO;
    char ret[8] = {0};
    method_getReturnType(m, ret, sizeof(ret));
    if (ret[0] != 'v') return NO;
    char a3[8] = {0}, a4[8] = {0};
    method_getArgumentType(m, 2, a3, sizeof(a3));
    method_getArgumentType(m, 3, a4, sizeof(a4));
    return a3[0] == '@' && a4[0] == '@';
}

static id ZUSListMenuModelFromContext(__unsafe_unretained id ctx, NSString **cidOut) {
    if (cidOut) *cidOut = nil;
    if (!ctx) return nil;
    NSString *cid = ZUSListUidOfModel(ctx);
    if (cid.length) { if (cidOut) *cidOut = cid; return ctx; }
    if (gListModelSels) {
        for (NSString *nm in gListModelSels) {
            SEL s = NSSelectorFromString(nm);
            if ([ctx respondsToSelector:s]) {
                @try {
                    id m = ((id (*)(id, SEL))objc_msgSend)(ctx, s);
                    NSString *c2 = ZUSListUidOfModel(m);
                    if (c2.length) { if (cidOut) *cidOut = c2; return m; }
                } @catch (NSException *e) {}
            }
        }
    }
    return nil;
}

static BOOL ZUSListModelIsGroup(__unsafe_unretained id model, NSInteger *rawOut) {
    // Tín hiệu nhóm: selector/KVC isGroup* trước (đáng tin
    // nhất), sau mới tới gtype/chatType/type dạng số (>= 2
    // coi là nhóm). Giá trị thô được trả ra để ghi log đối
    // chiếu — vòng này chưa có log máy thật nên mọi tín
    // hiệu đều là dự đoán có ghi chép.
    if (rawOut) *rawOut = -1;
    if (!model) return NO;
    for (NSString *nm in @[@"isGroup", @"isGroupChat", @"isGroupConversation"]) {
        SEL s = NSSelectorFromString(nm);
        if ([model respondsToSelector:s]) {
            @try {
                BOOL b = ((BOOL (*)(id, SEL))objc_msgSend)(model, s);
                if (rawOut) *rawOut = b ? 1 : 0;
                return b;
            } @catch (NSException *e) {}
        }
        id v = nil;
        @try { v = [model valueForKey:nm]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSNumber class]]) {
            if (rawOut) *rawOut = [v integerValue];
            return [v boolValue];
        }
    }
    for (NSString *k in @[@"gtype", @"chatType", @"type"]) {
        id v = nil;
        @try { v = [model valueForKey:k]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSNumber class]]) {
            NSInteger n = [v integerValue];
            if (rawOut) *rawOut = n;
            return n >= 2;
        }
    }
    return NO;
}

static BOOL ZUSListMenuIsDesignated(NSString *cid) {
    if (!cid.length) return NO;
    return [gBlurUidSet containsObject:cid] || ZUSPerChatBool(cid, @"blurchat");
}

static void ZUSListMenuSetDesignated(NSString *cid, BOOL group, BOOL on) {
    if (!cid.length) return;
    if (!on) {
        // Bỏ mờ: dọn cả hai sổ cho sạch, dù chỉ định từng
        // nằm ở sổ nào.
        if ([gBlurUidSet containsObject:cid]) {
            NSMutableArray *arr = [NSMutableArray array];
            for (NSString *u in gBlurUidSet) if (![u isEqualToString:cid]) [arr addObject:u];
            ZUSWriteSharedValue(ZUS_KEY_BLURUIDS, arr);
        }
        if (ZUSPerChatBool(cid, @"blurchat")) {
            NSMutableDictionary *per = [gPerChat mutableCopy] ?: [NSMutableDictionary dictionary];
            NSMutableDictionary *entry = [per[cid] mutableCopy] ?: [NSMutableDictionary dictionary];
            [entry removeObjectForKey:@"blurchat"];
            if (entry.count) per[cid] = entry;
            else [per removeObjectForKey:cid];
            ZUSWriteSharedValue(ZUS_KEY_PERCHAT, per);
        }
    } else if (group) {
        NSMutableDictionary *per = [gPerChat mutableCopy] ?: [NSMutableDictionary dictionary];
        NSMutableDictionary *entry = [per[cid] mutableCopy] ?: [NSMutableDictionary dictionary];
        entry[@"blurchat"] = @YES;
        per[cid] = entry;
        ZUSWriteSharedValue(ZUS_KEY_PERCHAT, per);
    } else {
        NSMutableArray *arr = [NSMutableArray array];
        id cur = ZUSReadObject(ZUS_KEY_BLURUIDS);
        if ([cur isKindOfClass:[NSArray class]]) [arr addObjectsFromArray:cur];
        if (![arr containsObject:cid]) [arr addObject:cid];
        ZUSWriteSharedValue(ZUS_KEY_BLURUIDS, arr);
    }
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), ZUS_NOTIFY, NULL, NULL, true);
    ZUSLoadPrefs();
}

static void ZUSListMenuRefreshVisible(void) {
    // Áp/gỡ mờ ngay: đi lại đường dò của pha dò (gốc cửa
    // sổ → bộ điều khiển tab → VC tab đầu → bảng) rồi bắt
    // mọi ô đang hiện chạy lại layout — móc layoutSubviews
    // tự quyết phủ hay gỡ theo sổ chỉ định vừa ghi.
    @try {
        UIWindow *win = ZUSKeyWindow();
        UIViewController *root = win.rootViewController;
        UITabBarController *tbc = nil;
        if ([root isKindOfClass:[UITabBarController class]]) tbc = (UITabBarController *)root;
        if (!tbc) {
            UITabBar *bar = win ? ZUSFindTabBar(win, nil) : nil;
            id dlg = bar.delegate;
            if ([dlg isKindOfClass:[UITabBarController class]]) tbc = (UITabBarController *)dlg;
        }
        if (!tbc) return;
        UIViewController *first = tbc.viewControllers.firstObject;
        UIViewController *inboxVC = first;
        if ([first isKindOfClass:[UINavigationController class]]) {
            UINavigationController *nav = (UINavigationController *)first;
            inboxVC = nav.topViewController ?: nav.viewControllers.firstObject;
        }
        if (!inboxVC) return;
        UITableView *table = nil;
        NSMutableArray *vs = [NSMutableArray arrayWithObject:[inboxVC view]];
        while (vs.count && !table) {
            UIView *cur = vs.lastObject;
            [vs removeLastObject];
            if ([cur isKindOfClass:[UITableView class]]) { table = (UITableView *)cur; break; }
            for (UIView *s in cur.subviews) [vs addObject:s];
        }
        if (!table) return;
        for (UITableViewCell *cell in table.visibleCells) {
            [cell setNeedsLayout];
            [cell layoutIfNeeded];
        }
    } @catch (NSException *e) {}
}

// ----- 1.4.48 (C): ÁP LẠI MỜ NGAY SAU KHI GHI
// CHỈ ĐỊNH -----
// Bản cũ: ghi chỉ định (qua bảng ZUS hay
// đường menu) chỉ đổi dữ liệu trong kho —
// các ô đang hiện trên danh sách chỉ nhận
// mờ ở lần xếp bố cục/cuộn kế tiếp nên anh
// thấy "chưa ăn tweak liền". Hàm này hẹn ở
// +0.05 giây trên hàng chờ chính: quét cây
// cửa sổ khoá tìm UICollectionView của
// danh sách (nhận diện bằng ô đang hiện
// thuộc một trong ba lớp ô hộp thư) rồi
// chạy thẳng thân áp mờ lên mọi ô đang
// hiện. Mọi điểm ghi chỉ định đều gọi:
// tay chạm nút nổi và công tắc "Làm mờ
// đoạn này" trong bảng ZUS; móc
// viewWillAppear của InboxViewController
// ở ngay dưới khối dò action-sheet cũng
// gọi mỗi lần quay lại tab Tin nhắn.
static int gListReapplyLog = 0;
static void ZUSListScheduleVisibleReapply(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        @try {
            UIWindow *win = ZUSKeyWindow();
            if (!win) return;
            UICollectionView *found = nil;
            NSMutableArray *stack = [NSMutableArray arrayWithObject:win];
            int walked = 0;
            while (stack.count && !found && walked < 6000) {
                UIView *cur = stack.lastObject;
                [stack removeLastObject];
                walked++;
                if ([cur isKindOfClass:[UICollectionView class]]) {
                    for (UIView *c in ((UICollectionView *)cur).visibleCells) {
                        BOOL isInbox = NO;
                        for (NSString *cn in @[@"UXInboxMessageCell", @"UXInboxAvatarGroupMessageCell", @"UXInboxZinstantCell"]) {
                            Class cl = NSClassFromString(cn);
                            if (cl && [c isKindOfClass:cl]) { isInbox = YES; break; }
                        }
                        if (isInbox) { found = (UICollectionView *)cur; break; }
                    }
                }
                if (!found) for (UIView *s in cur.subviews) [stack addObject:s];
            }
            if (!found) return;
            NSUInteger n = 0;
            for (UIView *c in found.visibleCells) { ZUSListBlurLayoutApply(c); n++; }
            if (gListReapplyLog < 20) {
                gListReapplyLog++;
                ZUSLog(@"mờ danh sách: áp lại ngay các ô đang hiện (số ô=%lu)", (unsigned long)n);
            }
        } @catch (NSException *e) {}
    });
}

static void ZUSListMenuSetId(__unsafe_unretained id obj, NSString *setName, __unsafe_unretained id value) {
    SEL s = NSSelectorFromString(setName);
    if (value && [obj respondsToSelector:s]) {
        @try { ((void (*)(id, SEL, id))objc_msgSend)(obj, s, value); } @catch (NSException *e) {}
    }
}

static void ZUSListMenuCopyProp(__unsafe_unretained id dst, __unsafe_unretained id src, NSString *getName, NSString *setName) {
    SEL g = NSSelectorFromString(getName);
    if ([src respondsToSelector:g]) {
        @try {
            id v = ((id (*)(id, SEL))objc_msgSend)(src, g);
            ZUSListMenuSetId(dst, setName, v);
        } @catch (NSException *e) {}
    }
}

static id ZUSListMenuParseCommon(int slot, __unsafe_unretained id self, SEL _cmd, __unsafe_unretained id actions, __unsafe_unretained id ctx) {
    id orig = gListMenuParseOrig[slot] ? ((id (*)(id, SEL, id, id))gListMenuParseOrig[slot])(self, _cmd, actions, ctx) : nil;
    if (!gEnabled || !gBlurPrivate) return orig;
    @try {
        if (![orig isKindOfClass:[NSArray class]]) return orig;
        NSArray *models = (NSArray *)orig;
        if (!models.count) return orig;
        Class vmCls = NSClassFromString(@"ContextMenuViewModel");
        if (!vmCls || ![models.firstObject isKindOfClass:vmCls]) return orig;
        SEL mtSel = sel_registerName("menuType");
        for (id item in models) {
            if ([item respondsToSelector:mtSel]) {
                @try {
                    if (((NSInteger (*)(id, SEL))objc_msgSend)(item, mtSel) == ZUSListMenuType) return orig;
                } @catch (NSException *e) {}
            }
        }
        Class chatEntCls = NSClassFromString(@"ChatEntity");
        Class talkItemCls = NSClassFromString(@"MessageTableItem");
        if ((chatEntCls && [ctx isKindOfClass:chatEntCls]) || (talkItemCls && [ctx isKindOfClass:talkItemCls])) {
            if (gListMenuInjectLog < 10) {
                gListMenuInjectLog++;
                ZUSLog(@"mờ danh sách: menu — ngữ cảnh %@ là đoạn chat, bỏ qua (lần %d)", ctx ? NSStringFromClass([ctx class]) : @"(nil)", gListMenuInjectLog);
            }
            return orig;
        }
        NSString *cid = nil;
        id model = ZUSListMenuModelFromContext(ctx, &cid);
        if (!cid.length) {
            if (gListMenuInjectLog < 10) {
                gListMenuInjectLog++;
                ZUSLog(@"mờ danh sách: menu qua cửa '%@' — không trích được mã đoạn từ ngữ cảnh %@, không gắn mục (lần %d)", NSStringFromSelector(gListMenuParseSels[slot]), ctx ? NSStringFromClass([ctx class]) : @"(nil)", gListMenuInjectLog);
            }
            return orig;
        }
        NSInteger graw = -1;
        BOOL isGroup = ZUSListModelIsGroup(model, &graw);
        BOOL desig = ZUSListMenuIsDesignated(cid);
        id vm = [[vmCls alloc] init];
        if (!vm) return orig;
        // Sao phong cách (màu chữ / màu icon / đệm trên) từ
        // mục đầu của menu như Anonymous vẫn làm, để mục
        // mới hoà vào menu sẵn của Zalo.
        id tmpl = models.firstObject;
        ZUSListMenuCopyProp(vm, tmpl, @"textColor", @"setTextColor:");
        ZUSListMenuCopyProp(vm, tmpl, @"disabledTextColor", @"setDisabledTextColor:");
        ZUSListMenuCopyProp(vm, tmpl, @"iconColor", @"setIconColor:");
        ZUSListMenuCopyProp(vm, tmpl, @"disabledIconColor", @"setDisabledIconColor:");
        {
            SEL gPad = sel_registerName("topTextPadding");
            SEL sPad = sel_registerName("setTopTextPadding:");
            if ([tmpl respondsToSelector:gPad] && [vm respondsToSelector:sPad]) {
                @try {
                    double pad = ((double (*)(id, SEL))objc_msgSend)(tmpl, gPad);
                    ((void (*)(id, SEL, double))objc_msgSend)(vm, sPad, pad);
                } @catch (NSException *e) {}
            }
        }
        ZUSListMenuSetId(vm, @"setText:", desig ? @"Bỏ làm mờ" : @"Làm mờ dòng này");
        ZUSListMenuSetId(vm, @"setIconImage:", ZUSAssetImage(@"eyeoff"));
        ZUSListMenuSetId(vm, @"setAccessibilityIdentifier:", @"zus_list_blur_toggle");
        SEL setTypeSel = sel_registerName("setMenuType:");
        if ([vm respondsToSelector:setTypeSel]) {
            @try { ((void (*)(id, SEL, NSInteger))objc_msgSend)(vm, setTypeSel, ZUSListMenuType); } @catch (NSException *e) {}
        }
        gListMenuPendingID = [cid copy];
        gListMenuPendingGroup = isGroup;
        NSMutableArray *mu = [models mutableCopy];
        [mu addObject:vm];
        if (gListMenuInjectLog < 10) {
            gListMenuInjectLog++;
            ZUSLog(@"mờ danh sách: menu qua cửa '%@' — đã gắn mục '%@' cho đoạn %@ (nhóm=%d, tín hiệu nhóm=%ld) (lần %d)", NSStringFromSelector(gListMenuParseSels[slot]), desig ? @"Bỏ làm mờ" : @"Làm mờ dòng này", cid, (int)isGroup, (long)graw, gListMenuInjectLog);
        }
        return [mu copy];
    } @catch (NSException *e) {
        return orig;
    }
}

static id ZUSListMenuParse0(id self, SEL _cmd, id a, id b) { return ZUSListMenuParseCommon(0, self, _cmd, a, b); }
static id ZUSListMenuParse1(id self, SEL _cmd, id a, id b) { return ZUSListMenuParseCommon(1, self, _cmd, a, b); }
static id ZUSListMenuParse2(id self, SEL _cmd, id a, id b) { return ZUSListMenuParseCommon(2, self, _cmd, a, b); }
static id ZUSListMenuParse3(id self, SEL _cmd, id a, id b) { return ZUSListMenuParseCommon(3, self, _cmd, a, b); }

static void ZUSListMenuTap(id self, SEL _cmd, id contextMenuView, NSInteger itemType) {
    if (itemType != ZUSListMenuType) {
        if (gListMenuOrigTap) gListMenuOrigTap(self, _cmd, contextMenuView, itemType);
        return;
    }
    NSString *cid = gListMenuPendingID;
    BOOL group = gListMenuPendingGroup;
    NSString *via = cid.length ? @"cất từ lúc gắn mục" : nil;
    if (!cid.length) {
        // Dự phòng: tự trích từ nút bấm / khung menu như
        // Anonymous vẫn làm với chatEntity/longpressItem.
        id found = nil;
        for (NSString *nm in @[@"inboxEntity", @"entity", @"model", @"item", @"conversationModel"]) {
            SEL s = NSSelectorFromString(nm);
            if ([self respondsToSelector:s]) {
                @try { found = ((id (*)(id, SEL))objc_msgSend)(self, s); } @catch (NSException *e) {}
                if (found) break;
            }
        }
        if (!found && contextMenuView) {
            for (NSString *iv in @[@"_inboxEntity", @"_entity", @"_model", @"_nodeModel"]) {
                @try { found = [contextMenuView valueForKey:iv]; } @catch (NSException *e) {}
                if (found) break;
            }
        }
        id m = ZUSListMenuModelFromContext(found, &cid);
        if (m) { NSInteger gr = -1; group = ZUSListModelIsGroup(m, &gr); }
        via = cid.length ? @"trích lúc chạm" : nil;
    }
    BOOL wasDesig = ZUSListMenuIsDesignated(cid);
    if (gListMenuTapLog < 10) {
        gListMenuTapLog++;
        ZUSLog(@"mờ danh sách: chạm mục menu — đoạn %@ (%@), nhóm=%d, đang chỉ định=%d (lần %d)", cid ?: @"(không trích được)", via ?: @"—", (int)group, (int)wasDesig, gListMenuTapLog);
    }
    void (^apply)(void) = ^{
        if (cid.length && gEnabled && gBlurPrivate) {
            ZUSListMenuSetDesignated(cid, group, !wasDesig);
            ZUSListMenuRefreshVisible();
            ZUSLog(@"mờ danh sách: đã %@ đoạn %@ — áp ngay trên danh sách", wasDesig ? @"BỎ làm mờ" : @"LÀM MỜ", cid);
        }
        gListMenuPendingID = nil;
    };
    SEL hideSel = sel_registerName("hideWithCompletion:animation:");
    if (contextMenuView && [contextMenuView respondsToSelector:hideSel]) {
        ((void (*)(id, SEL, void (^)(void), BOOL))objc_msgSend)(contextMenuView, hideSel, apply, YES);
    } else {
        if ([contextMenuView isKindOfClass:[UIView class]]) [(UIView *)contextMenuView removeFromSuperview];
        apply();
    }
}

static void ZUSListMenuConfig(id self, SEL _cmd, id model, id indexPath) {
    if (gListMenuOrigConfig) gListMenuOrigConfig(self, _cmd, model, indexPath);
    if (!model) return;
    SEL mtSel = sel_registerName("menuType");
    if (![model respondsToSelector:mtSel]) return;
    NSInteger t = 0;
    @try { t = ((NSInteger (*)(id, SEL))objc_msgSend)(model, mtSel); } @catch (NSException *e) { return; }
    if (t != ZUSListMenuType) return;
    SEL ibSel = sel_registerName("iconButton");
    if (![self respondsToSelector:ibSel]) return;
    @try {
        id btn = ((id (*)(id, SEL))objc_msgSend)(self, ibSel);
        if ([btn isKindOfClass:[UIButton class]]) {
            UIImage *img = ZUSAssetImage(@"eyeoff");
            if (img) {
                [(UIButton *)btn setImage:img forState:UIControlStateNormal];
                [(UIButton *)btn setImage:img forState:UIControlStateHighlighted];
            }
            ((UIButton *)btn).imageView.contentMode = UIViewContentModeScaleAspectFit;
        }
    } @catch (NSException *e) {}
}

static void ZUSListMenuHookCandidates(Class helper, BOOL classMethods) {
    Class target = classMethods ? object_getClass(helper) : helper;
    unsigned int cnt = 0;
    Method *list = class_copyMethodList(target, &cnt);
    for (unsigned int i = 0; i < cnt; i++) {
        SEL sel = method_getName(list[i]);
        NSString *nm = NSStringFromSelector(sel);
        if ([nm rangeOfString:@"ContextViewModels"].location == NSNotFound) continue;
        if (!ZUSListMenuShapeOK(list[i])) {
            ZUSLog(@"mờ danh sách: menu — cửa '%@' (%@) không đạt hình dạng (%s), bỏ qua", nm, classMethods ? @"class" : @"instance", method_getTypeEncoding(list[i]) ?: "?");
            continue;
        }
        if (gListMenuParseCount >= 4) {
            ZUSLog(@"mờ danh sách: menu — cửa '%@' đạt hình dạng nhưng đã hết khe móc (4), bỏ qua", nm);
            continue;
        }
        int slot = gListMenuParseCount;
        IMP imp = (slot == 0) ? (IMP)ZUSListMenuParse0 : (slot == 1) ? (IMP)ZUSListMenuParse1 : (slot == 2) ? (IMP)ZUSListMenuParse2 : (IMP)ZUSListMenuParse3;
        gListMenuParseSels[slot] = sel;
        MSHookMessageEx(target, sel, imp, &gListMenuParseOrig[slot]);
        gListMenuParseCount++;
        ZUSLog(@"mờ danh sách: menu — cửa '%@' (%@, mã hoá %s) đạt hình dạng, đã gắn móc khe %d", nm, classMethods ? @"class" : @"instance", method_getTypeEncoding(list[i]) ?: "?", slot);
    }
    if (list) free(list);
}

static void ZUSInstallListMenu(void) {
    if (gListMenuStarted) return;
    gListMenuStarted = YES;
    Class helper = NSClassFromString(@"ContextMenuHelper");
    if (!helper) {
        ZUSLog(@"mờ danh sách: menu — chưa thấy lớp ContextMenuHelper, vòng này không gắn mục menu");
        return;
    }
    // (a) DÒ: liệt kê một lần mỗi phiên, chỉ ghi log.
    if (!gListMenuProbed) {
        gListMenuProbed = YES;
        unsigned int cnt = 0;
        Method *list = class_copyMethodList(helper, &cnt);
        for (unsigned int i = 0; i < cnt; i++) {
            NSString *nm = NSStringFromSelector(method_getName(list[i]));
            if ([nm rangeOfString:@"ContextViewModels"].location != NSNotFound)
                ZUSLog(@"mờ danh sách: dò menu — ContextMenuHelper (instance) %@ — mã hoá %s", nm, method_getTypeEncoding(list[i]) ?: "?");
        }
        if (list) free(list);
        Class meta = object_getClass(helper);
        cnt = 0;
        list = class_copyMethodList(meta, &cnt);
        for (unsigned int i = 0; i < cnt; i++) {
            NSString *nm = NSStringFromSelector(method_getName(list[i]));
            if ([nm rangeOfString:@"ContextViewModels"].location != NSNotFound)
                ZUSLog(@"mờ danh sách: dò menu — ContextMenuHelper (class) %@ — mã hoá %s", nm, method_getTypeEncoding(list[i]) ?: "?");
        }
        if (list) free(list);
    }
    // 1.4.35 (dò cửa menu — CHỈ GHI LOG): liệt kê các
    // method khác của ContextMenuHelper có "Menu" trong
    // tên nhưng không phải cửa ContextViewModels đã
    // biết — ứng viên dựng menu danh sách cho vòng sau.
    {
        unsigned int cnt = 0;
        Method *list = class_copyMethodList(helper, &cnt);
        for (unsigned int i = 0; i < cnt; i++) {
            NSString *nm = NSStringFromSelector(method_getName(list[i]));
            if ([nm rangeOfString:@"Menu"].location != NSNotFound && [nm rangeOfString:@"ContextViewModels"].location == NSNotFound)
                ZUSLog(@"mờ danh sách: dò cửa menu — ContextMenuHelper (instance) %@ — mã hoá %s", nm, method_getTypeEncoding(list[i]) ?: "?");
        }
        if (list) free(list);
        Class meta = object_getClass(helper);
        cnt = 0;
        list = class_copyMethodList(meta, &cnt);
        for (unsigned int i = 0; i < cnt; i++) {
            NSString *nm = NSStringFromSelector(method_getName(list[i]));
            if ([nm rangeOfString:@"Menu"].location != NSNotFound && [nm rangeOfString:@"ContextViewModels"].location == NSNotFound)
                ZUSLog(@"mờ danh sách: dò cửa menu — ContextMenuHelper (class) %@ — mã hoá %s", nm, method_getTypeEncoding(list[i]) ?: "?");
        }
        if (list) free(list);
    }
    // (b) GẮN các cửa parse đạt hình dạng.
    ZUSListMenuHookCandidates(helper, NO);
    ZUSListMenuHookCandidates(helper, YES);
    // (c) Cửa chạm + cửa cấu hình ô menu (chuỗi orig với
    // Anonymous — mỗi móc chỉ nhận menuType của mình).
    BOOL tapOK = NO, cfgOK = NO;
    Class btnCls = NSClassFromString(@"MenuButton");
    SEL tapSel = sel_registerName("contextMenuView:didTapAtItemType:");
    Method tm = btnCls ? class_getInstanceMethod(btnCls, tapSel) : NULL;
    if (tm && ZUSListMenuTapShapeOK(tm)) {
        MSHookMessageEx(btnCls, tapSel, (IMP)ZUSListMenuTap, (IMP *)&gListMenuOrigTap);
        tapOK = YES;
        ZUSLog(@"mờ danh sách: menu — đã gắn móc cửa chạm contextMenuView:didTapAtItemType: (mã hoá %s)", method_getTypeEncoding(tm) ?: "?");
    } else {
        ZUSLog(@"mờ danh sách: menu — cửa chạm contextMenuView:didTapAtItemType: không có hoặc lạ hình dạng (%s), không gắn", tm ? (method_getTypeEncoding(tm) ?: "?") : "(không có)");
    }
    Class cellCls = NSClassFromString(@"ContextMenuCollectionViewCell");
    SEL cfgSel = sel_registerName("configCell:atIndexPath:");
    Method cm = cellCls ? class_getInstanceMethod(cellCls, cfgSel) : NULL;
    if (cm && ZUSListMenuConfigShapeOK(cm)) {
        MSHookMessageEx(cellCls, cfgSel, (IMP)ZUSListMenuConfig, (IMP *)&gListMenuOrigConfig);
        cfgOK = YES;
        ZUSLog(@"mờ danh sách: menu — đã gắn móc cửa cấu hình ô menu configCell:atIndexPath:");
    } else {
        ZUSLog(@"mờ danh sách: menu — cửa cấu hình ô menu không có hoặc lạ hình dạng, bỏ qua (mục vẫn gắn, chỉ không ép icon)");
    }
    if (gListMenuParseCount == 0)
        ZUSLog(@"mờ danh sách: menu — KHÔNG cửa parse nào đạt kiểm tra hình dạng, vòng này menu giữ nguyên như gốc");
    else
        ZUSLog(@"mờ danh sách: menu — tổng kết: %d cửa parse, cửa chạm=%d, cửa cấu hình=%d", gListMenuParseCount, (int)tapOK, (int)cfgOK);
}

// 1.4.35 (dò cửa menu của màn hình danh sách — CHỈ GHI
// LOG, không gắn móc hành vi nào qua cửa mới tìm được):
// chạy một lần mỗi phiên, do bộ dò danh sách gọi khi đã
// tìm thấy màn hình danh sách. Liệt kê các method của
// lớp màn hình có "longpress"/"actionsheet"/"contextmenu"
// trong tên kèm mã hoá, và kiểm tra đường menu ngữ cảnh
// UIKit gốc (VC tự khai / delegate của bảng) — vòng sau
// bám vào đây để gắn mục menu qua đúng cửa thật.
static BOOL gListMenuInboxProbed = NO;
static void ZUSListMenuProbeInboxVC(__unsafe_unretained id vc, __unsafe_unretained id scroll) {
    if (gListMenuInboxProbed || !vc) return;
    gListMenuInboxProbed = YES;
    Class cls = [(id)vc class];
    ZUSLog(@"mờ danh sách: dò cửa menu — màn hình danh sách là lớp %@, bảng/bộ sưu tập lớp %@", NSStringFromClass(cls), scroll ? NSStringFromClass([(id)scroll class]) : @"(không có)");
    unsigned int cnt = 0;
    Method *list = class_copyMethodList(cls, &cnt);
    for (unsigned int i = 0; i < cnt; i++) {
        NSString *nm = NSStringFromSelector(method_getName(list[i]));
        NSString *low = nm.lowercaseString;
        if ([low containsString:@"longpress"] || [low containsString:@"actionsheet"] || [low containsString:@"contextmenu"]) {
            ZUSLog(@"mờ danh sách: dò cửa menu — %@ %@ — mã hoá %s", NSStringFromClass(cls), nm, method_getTypeEncoding(list[i]) ?: "?");
        }
    }
    if (list) free(list);
    SEL tvSel = sel_registerName("tableView:contextMenuConfigurationForRowAtIndexPath:point:");
    SEL cvSel = sel_registerName("collectionView:contextMenuConfigurationForItemAtIndexPath:point:");
    BOOL vcTable = [cls instancesRespondToSelector:tvSel];
    BOOL vcColl = [cls instancesRespondToSelector:cvSel];
    id dlg = nil;
    @try { dlg = [(id)scroll delegate]; } @catch (NSException *e) {}
    BOOL dlgTable = dlg ? [dlg respondsToSelector:tvSel] : NO;
    BOOL dlgColl = dlg ? [dlg respondsToSelector:cvSel] : NO;
    ZUSLog(@"mờ danh sách: dò cửa menu — menu ngữ cảnh UIKit gốc: VC tự khai (bảng=%d, bộ sưu tập=%d), delegate của bảng (bảng=%d, bộ sưu tập=%d)", (int)vcTable, (int)vcColl, (int)dlgTable, (int)dlgColl);
}


// ----- 1.4.37: dò ACTION-SHEET của màn hình danh sách (CHỈ GHI LOG) -----
// Dò 1.4.36 đã loại đường menu ngữ cảnh UIKit gốc
// (cả VC lẫn delegate của bảng đều không khai), và
// InboxViewController chỉ còn hai ứng viên:
// showChatLabelSettingActionSheetWithLog: (mã hoá
// v20@0:8B16 — tên đã tự khai là ACTION SHEET) và
// onFilterButtonLongPressed: (nút lọc, không phải
// dòng). Nghi vấn: menu ấn-giữ một dòng là
// UIAlertController kiểu action sheet bật từ chính
// màn hình danh sách. Hai móc dò dưới đây CHỈ ghi
// log rồi gọi gốc nguyên trạng: (1) presentViewController
// CHỈ trên lớp InboxViewController — đối tượng được
// hiện là UIAlertController thì ghi title/message/
// kiểu và TỰA của mọi nút; (2) chính cửa
// showChatLabelSettingActionSheetWithLog: — ghi
// lần gọi + tham số BOOL. Cả hai cửa đều kiểm tra
// mã hoá trước khi gắn (bài học #54): lệch là chỉ
// ghi log, không gắn.
static void (*gListSheetOrigPresent)(id, SEL, id, BOOL, id) = NULL;
static void ZUSListSheetPresent(id rcv, SEL _cmd, id presented, BOOL animated, id completion) {
    if ([presented isKindOfClass:[UIAlertController class]]) {
        @try {
            UIAlertController *ac = (UIAlertController *)presented;
            NSMutableArray *titles = [NSMutableArray array];
            for (UIAlertAction *a in ac.actions) [titles addObject:a.title ?: @"(không tên)"];
            ZUSLog(@"mờ danh sách: dò action-sheet — %@ | title=%@ | message=%@ | nút: [%@]",
                   ac.preferredStyle == UIAlertControllerStyleActionSheet ? @"actionSheet" : @"alert",
                   ac.title ?: @"(không có)", ac.message ?: @"(không có)", [titles componentsJoinedByString:@", "]);
        } @catch (NSException *e) {}
    }
    if (gListSheetOrigPresent) gListSheetOrigPresent(rcv, _cmd, presented, animated, completion);
}

static void (*gListSheetOrigLabel)(id, SEL, BOOL) = NULL;
static void ZUSListSheetLabelHook(id rcv, SEL _cmd, BOOL flag) {
    ZUSLog(@"mờ danh sách: dò action-sheet — showChatLabelSettingActionSheetWithLog: được gọi (tham số BOOL=%d)", (int)flag);
    if (gListSheetOrigLabel) gListSheetOrigLabel(rcv, _cmd, flag);
}

static BOOL gListSheetProbed = NO;
static void ZUSInstallListSheetProbe(void) {
    if (gListSheetProbed) return;
    gListSheetProbed = YES;
    Class cls = NSClassFromString(@"InboxViewController");
    if (!cls) {
        ZUSLog(@"mờ danh sách: dò action-sheet — chưa thấy lớp InboxViewController, vòng này không gắn dò");
        return;
    }
    SEL ps = @selector(presentViewController:animated:completion:);
    Method pm = class_getInstanceMethod(cls, ps);
    const char *penc = pm ? method_getTypeEncoding(pm) : NULL;
    // 1.4.38: mã hoá thật đo được trên máy (log
    // 1.4.37) là v36@0:8@16B24@?28 — bản 1.4.37 đòi
    // v40@0:8@16B24@?32 nên tự chặn chính móc dò này.
    if (pm && penc && strcmp(penc, "v36@0:8@16B24@?28") == 0) {
        MSHookMessageEx(cls, ps, (IMP)ZUSListSheetPresent, (IMP *)&gListSheetOrigPresent);
        ZUSLog(@"mờ danh sách: dò action-sheet — đã gắn dò presentViewController trên InboxViewController (mã hoá %s)", penc);
    } else {
        ZUSLog(@"mờ danh sách: dò action-sheet — presentViewController của InboxViewController lạ hình dạng (%s) — không gắn", penc ?: "(không có)");
    }
    SEL ls = sel_registerName("showChatLabelSettingActionSheetWithLog:");
    Method lm = class_getInstanceMethod(cls, ls);
    const char *lenc = lm ? method_getTypeEncoding(lm) : NULL;
    if (lm && lenc && strcmp(lenc, "v20@0:8B16") == 0) {
        MSHookMessageEx(cls, ls, (IMP)ZUSListSheetLabelHook, (IMP *)&gListSheetOrigLabel);
        ZUSLog(@"mờ danh sách: dò action-sheet — đã gắn dò showChatLabelSettingActionSheetWithLog: (mã hoá %s)", lenc);
    } else {
        ZUSLog(@"mờ danh sách: dò action-sheet — showChatLabelSettingActionSheetWithLog: không có hoặc lạ hình dạng (%s) — không gắn", lenc ?: "(không có)");
    }
}

// ----- 1.4.48 (C): MÓC viewWillAppear CỦA
// InboxViewController — QUAY LẠI TAB LÀ ÁP
// LẠI MỜ NGAY -----
// Cùng lý do "chưa ăn liền": chỉ định ghi
// lúc đang ở màn hình khác (bảng ZUS mở
// trong đoạn chat) thì danh sách phía sau
// chưa hề xếp lại. Móc này gọi orig nguyên
// vẹn, rồi — CHỈ khi ít nhất một trong hai
// kho chỉ định không rỗng (sổ uid, hoặc có
// đoạn nào mang cờ blurchat trong kho
// perChat) — hẹn áp lại mờ trên các ô
// đang hiện. Kiểm tra hình dạng trước khi
// gắn đúng bài học #54: mã hoá phải đúng
// v20@0:8B16 (void, một tham số BOOL —
// đúng mã hoá thật của
// showChatLabelSettingActionSheetWithLog:
// đã đo ở 1.4.37); lệch là chỉ ghi log.
static void (*gListInboxOrigViewWillAppear)(id, SEL, BOOL) = NULL;
static void ZUSListInboxViewWillAppear(id rcv, SEL _cmd, BOOL animated) {
    if (gListInboxOrigViewWillAppear) gListInboxOrigViewWillAppear(rcv, _cmd, animated);
    @try {
        BOOL any = (gBlurUidSet.count > 0);
        if (!any) {
            for (NSString *k in gPerChat.allKeys) {
                id e = gPerChat[k];
                if ([e isKindOfClass:[NSDictionary class]] && [e[@"blurchat"] boolValue]) { any = YES; break; }
            }
        }
        if (any) ZUSListScheduleVisibleReapply();
    } @catch (NSException *e) {}
}

static BOOL gListInboxAppearInstalled = NO;
static void ZUSInstallListInboxAppear(void) {
    if (gListInboxAppearInstalled) return;
    gListInboxAppearInstalled = YES;
    Class cls = NSClassFromString(@"InboxViewController");
    if (!cls) {
        ZUSLog(@"mờ danh sách: móc viewWillAppear — chưa thấy lớp InboxViewController, vòng này không gắn");
        return;
    }
    SEL sel = @selector(viewWillAppear:);
    Method m = class_getInstanceMethod(cls, sel);
    const char *enc = m ? method_getTypeEncoding(m) : NULL;
    if (m && enc && strcmp(enc, "v20@0:8B16") == 0) {
        MSHookMessageEx(cls, sel, (IMP)ZUSListInboxViewWillAppear, (IMP *)&gListInboxOrigViewWillAppear);
        ZUSLog(@"mờ danh sách: đã gắn móc viewWillAppear trên InboxViewController (mã hoá %s) — quay lại tab Tin nhắn là áp lại mờ ngay", enc);
    } else {
        ZUSLog(@"mờ danh sách: viewWillAppear của InboxViewController lạ hình dạng (%s) — không gắn", enc ?: "(không có)");
    }
}


// ----- 1.1.5: mã đoạn chat hiện tại + khoá đoạn chat bằng Face ID -----
// Trích mã đoạn chat từ màn hình chat đang mở: thử các đối tượng giữ
// cuộc trò chuyện (theo nhiều khoá quen thuộc) rồi đọc khoá mã/tên bằng
// KVC có bọc lỗi. Trúng thì: cài riêng theo đoạn, khoá Face ID và nhật ký
// theo đoạn cùng hoạt động; trượt thì log một lần để vòng sau bám đúng,
// các tính năng đó nằm im — lõi chặn không phụ thuộc vào việc này.
static BOOL gThreadExtractLogged = NO;
static __weak id gZUSCurrentModel = nil;

static void ZUSCaptureCurrentThread(__unsafe_unretained id vc) {
    @try {
        id objs[8];
        const char *via[8];
        int n = 0;
        objs[n] = vc; via[n++] = "vc";
        const char *holderKeys[] = {"conversationModel", "chatEntity", "entity", "talkEntity", "conversation", "model"};
        for (int i = 0; i < 6 && n < 8; i++) {
            id o = nil;
            @try { o = [(id)vc valueForKey:@(holderKeys[i])]; } @catch (NSException *e) {}
            if (o && o != (id)vc) { objs[n] = o; via[n++] = holderKeys[i]; }
        }
        NSArray *idKeys = @[@"threadId", @"conversationId", @"chatId", @"threadID", @"zaloId", @"uid", @"userId", @"id"];
        NSArray *nameKeys = @[@"displayName", @"displayname", @"name", @"contactName", @"title"];
        for (int i = 0; i < n; i++) {
            id o = objs[i];
            if (!o) continue;
            NSString *foundId = nil;
            for (NSString *k in idKeys) {
                id v = nil;
                @try { v = [o valueForKey:k]; } @catch (NSException *e) {}
                if ([v isKindOfClass:[NSString class]] && [v length]) { foundId = v; break; }
                if ([v isKindOfClass:[NSNumber class]]) { foundId = [v stringValue]; break; }
            }
            if (!foundId) continue;
            NSString *foundName = nil;
            for (NSString *k in nameKeys) {
                id v = nil;
                @try { v = [o valueForKey:k]; } @catch (NSException *e) {}
                if ([v isKindOfClass:[NSString class]] && [v length]) { foundName = v; break; }
            }
            if (![foundId isEqualToString:gZUSCurrentThreadID])
                ZUSLog(@"đoạn chat hiện tại: id=%@ tên=%@ (qua %@, lớp %@)", foundId, foundName ?: @"—", @(via[i]), NSStringFromClass([o class]));
            gZUSCurrentThreadID = [foundId copy];
            gZUSCurrentModel = o;
            if (foundName.length) gZUSCurrentThreadName = [foundName copy];
            return;
        }
        if (!gThreadExtractLogged) {
            gThreadExtractLogged = YES;
            ZUSLog(@"chưa trích được mã đoạn chat từ %@ — cài riêng/khoá/nhật ký theo đoạn tạm nghỉ vòng này", NSStringFromClass([(id)vc class]));
        }
    } @catch (NSException *e) {
        ZUSLog(@"lỗi trích mã đoạn chat: %@", e.name);
    }
}

static NSMutableSet *gZUSUnlockedThreads = nil;
static NSString *gZUSLastThreadID = nil;

static void ZUSPromptUnlock(UIViewController *vc, UIView *veil) {
    LAContext *ctx = [[LAContext alloc] init];
    NSError *err = nil;
    if (![ctx canEvaluatePolicy:LAPolicyDeviceOwnerAuthentication error:&err]) {
        // Máy không có Face ID/mật mã khả dụng: mở tạm để không khoá cứng
        // chính chủ máy khỏi đoạn chat của mình, có ghi log rõ ràng.
        ZUSLog(@"khoá đoạn chat: không đánh giá được xác thực (%@) — mở tạm tránh khoá cứng", err.localizedDescription);
        [veil removeFromSuperview];
        if (!gZUSUnlockedThreads) gZUSUnlockedThreads = [NSMutableSet set];
        if (gZUSCurrentThreadID) [gZUSUnlockedThreads addObject:gZUSCurrentThreadID];
        return;
    }
    [ctx evaluatePolicy:LAPolicyDeviceOwnerAuthentication localizedReason:@"Mở đoạn chat đã khoá bằng ZUS" reply:^(BOOL ok, NSError *e) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (ok) {
                [veil removeFromSuperview];
                if (!gZUSUnlockedThreads) gZUSUnlockedThreads = [NSMutableSet set];
                if (gZUSCurrentThreadID) [gZUSUnlockedThreads addObject:gZUSCurrentThreadID];
                ZUSLog(@"khoá đoạn chat: xác thực OK cho đoạn %@", gZUSCurrentThreadID);
            } else {
                ZUSLog(@"khoá đoạn chat: xác thực trượt (%@) — quay lại danh sách", e.localizedDescription);
                UINavigationController *nav = vc.navigationController;
                if (nav) [nav popViewControllerAnimated:YES];
                else [vc dismissViewControllerAnimated:YES completion:nil];
            }
        });
    }];
}

// Nếu đoạn đang mở nằm trong danh sách khoá: phủ mờ + bắt xác thực.
// Sang đoạn khác rồi quay lại thì phải xác thực lại; mở bảng ZUS ngay
// trong đoạn (modal phủ lên) thì không bị hỏi lại.
static void ZUSApplyChatLockIfNeeded(__unsafe_unretained id self) {
    NSString *tid = gZUSCurrentThreadID;
    if (!tid.length) return;
    if (![tid isEqualToString:gZUSLastThreadID]) {
        [gZUSUnlockedThreads removeObject:tid];
        gZUSLastThreadID = [tid copy];
    }
    if (!gLockedChats[tid]) return;
    if ([gZUSUnlockedThreads containsObject:tid]) return;
    UIViewController *vc = (UIViewController *)self;
    UIView *v = vc.view;
    if (!v || [v viewWithTag:23126]) return;
    @try {
        static ZUSInAppHandler *lockHandler = nil;
        if (!lockHandler) lockHandler = [[ZUSInAppHandler alloc] init];
        UIVisualEffectView *veil = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemMaterial]];
        veil.tag = 23126;
        veil.frame = v.bounds;
        veil.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        UILabel *lab = [[UILabel alloc] initWithFrame:veil.bounds];
        lab.text = @"Đoạn chat đã khoá bằng ZUS\nChạm để xác thực bằng Face ID";
        lab.numberOfLines = 2;
        lab.textAlignment = NSTextAlignmentCenter;
        lab.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [veil.contentView addSubview:lab];
        [veil addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:lockHandler action:@selector(zu_unlockTap:)]];
        [v addSubview:veil];
        ZUSLog(@"khoá đoạn chat: đã phủ khoá đoạn %@", tid);
        ZUSPromptUnlock(vc, veil);
    } @catch (NSException *e) {
        ZUSLog(@"lỗi phủ khoá đoạn chat: %@", e.name);
    }
}

static void (*gOrigChatAppear)(__unsafe_unretained id, SEL, BOOL) = NULL;
static BOOL gInAppInstalled = NO;
static ZUSInAppHandler *gInAppHandler = nil;
static void ZUSInstallTabBarGesture(void);

// Điểm bám duy nhất vào giao diện Zalo: viewWillAppear: của lớp màn hình chat.
// LUÔN chạy bản gốc trước; phần thêm nút bọc try/catch, tắt công tắc thì gỡ nút.
static void ZUSChatViewWillAppear(__unsafe_unretained id self, SEL _cmd, BOOL animated) {
    if (gOrigChatAppear) gOrigChatAppear(self, _cmd, animated);
    ZUSLoadPrefs();
    ZUSApplyAwake();
    ZUSInstallTabBarGesture();
    ZUSCaptureCurrentThread(self);
    ZUSApplyChatLockIfNeeded(self);
    ZUSChatFeaturesOnAppear(self);
    @try {
        UIViewController *vc = (UIViewController *)self;
        UIView *v = vc.view;
        if (!v) return;
        UIView *existing = [v viewWithTag:23125]; // "ZUS"
        if (!gInAppUI) { [existing removeFromSuperview]; return; } // 1.1.2: nút là lối vào cài đặt — luôn hiện kể cả khi tổng tắt, kẻo lỡ tắt là khoá ngoài
        if (existing) return;
        if (!gInAppHandler) gInAppHandler = [[ZUSInAppHandler alloc] init];
        UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
        b.tag = 23125;
        UIImage *bi = ZUSButtonImage();
        if (bi) {
            [b setImage:bi forState:UIControlStateNormal];
            b.imageView.contentMode = UIViewContentModeScaleAspectFill;
        } else {
            [b setTitle:@"ZUS" forState:UIControlStateNormal];
            [b setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            b.titleLabel.font = [UIFont boldSystemFontOfSize:13];
            b.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.45];
        }
        b.layer.cornerRadius = 22;
        b.layer.masksToBounds = YES;
        b.frame = CGRectMake(v.bounds.size.width - 56, v.bounds.size.height - 150, 44, 44);
        b.autoresizingMask = UIViewAutoresizingFlexibleLeftMargin | UIViewAutoresizingFlexibleTopMargin;
        [b addTarget:gInAppHandler action:@selector(zu_openSettings:) forControlEvents:UIControlEventTouchUpInside];
        // 1.4.18: anh đã từng kéo nút tới chỗ khác thì mở đúng chỗ đã
        // lưu (tỉ lệ tâm nút theo khung chat); chưa kéo bao giờ thì
        // giữ vị trí mặc định ở trên. Kèm recognizer kéo thả.
        id savedEyeX = ZUSReadObject(ZUS_KEY_EYEPOSX);
        id savedEyeY = ZUSReadObject(ZUS_KEY_EYEPOSY);
        if ([savedEyeX isKindOfClass:[NSNumber class]] && [savedEyeY isKindOfClass:[NSNumber class]]) {
            CGFloat fx = [savedEyeX doubleValue], fy = [savedEyeY doubleValue];
            if (fx > 0.0 && fx < 1.0 && fy > 0.0 && fy < 1.0) {
                // 1.4.19: kẹp tâm nút vào vùng an toàn — vị trí đã
                // lưu từ bản cũ có thể nằm trong vùng chết sau
                // thanh tiêu đề (máy anh: y=0.032) thì tự rơi về
                // ngay dưới thanh trên, thấy và túm lại được.
                CGPoint raw = CGPointMake(fx * v.bounds.size.width, fy * v.bounds.size.height);
                CGPoint safe = ZUSEyeClampCenter(raw, v);
                if (safe.x - raw.x > 1.0 || raw.x - safe.x > 1.0 || safe.y - raw.y > 1.0 || raw.y - safe.y > 1.0) {
                    ZUSLog(@"nút mắt: vị trí đã lưu (x=%.3f, y=%.3f) nằm ngoài vùng an toàn — đã kéo về chỗ thấy được", fx, fy);
                }
                b.center = safe;
            }
        }
        UIPanGestureRecognizer *eyePan = [[UIPanGestureRecognizer alloc] initWithTarget:gInAppHandler action:@selector(zu_eyePan:)];
        [b addGestureRecognizer:eyePan];
        [v addSubview:b];
        // 1.1.7: gắn ấn-giữ riêng vào khung cuộn của màn hình chat để mở
        // tuỳ chọn tải video/ảnh/dịch cho từng tin — không móc hàm nào
        // của Zalo, chỉ thêm một recognizer của mình.
        @try {
            UIView *scroll = nil;
            NSMutableArray *stack = [NSMutableArray arrayWithObject:v];
            while (stack.count && !scroll) {
                UIView *cur = stack.lastObject;
                [stack removeLastObject];
                if ([cur isKindOfClass:[UITableView class]] || [cur isKindOfClass:[UICollectionView class]]) { scroll = cur; break; }
                for (UIView *sub in cur.subviews) [stack addObject:sub];
            }
            if (scroll && !objc_getAssociatedObject(scroll, &kZUSMediaLPAssoc)) {
                objc_setAssociatedObject(scroll, &kZUSMediaLPAssoc, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
                static ZUSInAppHandler *mediaHandler = nil;
                if (!mediaHandler) mediaHandler = [[ZUSInAppHandler alloc] init];
                UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:mediaHandler action:@selector(zu_mediaLongPress:)];
                lp.minimumPressDuration = 0.45;
                [scroll addGestureRecognizer:lp];
                ZUSLog(@"media: đã gắn ấn-giữ vào %@ của màn hình chat", NSStringFromClass([scroll class]));
            }
        } @catch (NSException *e) {
            ZUSLog(@"media: lỗi gắn ấn-giữ: %@", e.name);
        }
    } @catch (NSException *e) {
        ZUSLog(@"lỗi khi thêm nút trong Zalo: %@", e.name);
    }
}

static void ZUSInstallInAppButton(void) {
    if (gInAppInstalled) return;
    Class cls = objc_getClass("BaseChatTVC");
    if (!cls) { ZUSLog(@"không thấy BaseChatTVC — không lắp nút trong Zalo"); return; }
    SEL sel = @selector(viewWillAppear:);
    Method m = class_getInstanceMethod(cls, sel);
    if (!m || !ZUSEncodingIsSafe(m)) { ZUSLog(@"không lắp nút trong Zalo (viewWillAppear: không đạt cổng kiểm tra)"); return; }
    MSHookMessageEx(cls, sel, (IMP)ZUSChatViewWillAppear, (IMP *)&gOrigChatAppear);
    if (gOrigChatAppear) { gInAppInstalled = YES; ZUSLog(@"đã lắp nút cài đặt trong màn hình chat"); }
    else ZUSLog(@"lắp nút trong Zalo HỎNG");
}

// ---------------- Điểm vào ----------------

// ----- Ấn giữ thanh tab mở bảng ZUS (1.1.1, anh chốt thay lối vào chính) -----
// Không móc hàm nào của Zalo: chỉ gắn UILongPressGestureRecognizer vào
// UITabBar. Tìm thanh theo hai đường: UITabBarController gốc trước, dự phòng
// quét cây view của cửa sổ chính (dùng ngăn xếp tường minh, KHÔNG đệ quy
// bằng block). Không thấy UITabBar (Zalo tự vẽ thanh riêng) thì ghi log cấu
// trúc cửa sổ để vòng sau bám đúng — tuyệt đối không gắn bừa vào view lạ.
static BOOL gTabGestureInstalled = NO;
static void ZUSInstallTabBarGesture(void) {
    if (gTabGestureInstalled) return;
    if (!gLongPressTab) return; // công tắc ấn-giữ tắt thì không gắn gì cả
    @try {
        UIWindow *win = ZUSKeyWindow();
        if (!win) return; // giao diện chưa lên — lần mở chat / hẹn giờ sau sẽ gắn tiếp
        NSString *how = nil;
        UITabBar *tabBar = ZUSFindTabBar(win, &how);
        if (!tabBar) {
            UIViewController *root = win.rootViewController;
            NSMutableArray *names = [NSMutableArray array];
            if (root.view) for (UIView *sub in root.view.subviews)
                [names addObject:[NSString stringWithFormat:@"%@(y=%.0f,h=%.0f)", NSStringFromClass([sub class]), sub.frame.origin.y, sub.frame.size.height]];
            ZUSLog(@"ấn-giữ tab: chưa thấy UITabBar (gốc=%@) — các view con của view gốc: %@", NSStringFromClass([root class]), [names componentsJoinedByString:@", "]);
            return;
        }
        if (!gInAppHandler) gInAppHandler = [[ZUSInAppHandler alloc] init];
        UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:gInAppHandler action:@selector(zu_openSettingsFromGesture:)];
        lp.delegate = gInAppHandler; // 1.4.37: tai nghe trên thanh cũng qua delegate — để chốt chặn "bảng đang hiện" áp cho cả hai tai nghe (trước đây tai này không có delegate)
        lp.minimumPressDuration = 0.5;
        lp.allowableMovement = 12; // 1.3.4: ngón cái giữ lâu hay trôi nhẹ — nới độ trôi cho khỏi rớt ấn-giữ
        lp.cancelsTouchesInView = YES; // ấn giữ ăn luôn cái chạm — không nhảy tab
        [tabBar addGestureRecognizer:lp];
        ZUSLog(@"đã gắn ấn-giữ mở bảng ZUS vào thanh tab (%@, lớp %@)", how, NSStringFromClass([tabBar class]));
        // 1.3.4: ghi khung thật của thanh + safe-area đáy để đối chiếu vùng
        // nhận (máy tai thỏ: khung 83pt = 49 nội dung + 34 safe-area).
        ZUSLog(@"ấn-giữ tab: khung thanh %@, safeArea đáy=%.0f", NSStringFromCGRect(tabBar.frame), tabBar.safeAreaInsets.bottom);
        // 1.3.3: gắn thêm tai nghe lên các lớp bao ngoài thanh tab —
        // log 1.3.2 cho thấy chạm không xuống được thanh thật (bị lớp
        // giao diện riêng của Zalo phủ lên). Tai nghe lớp ngoài chỉ
        // NGHE (không ăn chạm), delegate lọc đúng vùng thanh tab.
        NSMutableArray *hosts = [NSMutableArray array];
        if (tabBar.superview) [hosts addObject:tabBar.superview];
        if (![hosts containsObject:win]) [hosts addObject:win];
        for (UIView *host in hosts) {
            UILongPressGestureRecognizer *lp2 = [[UILongPressGestureRecognizer alloc] initWithTarget:gInAppHandler action:@selector(zu_openSettingsFromParentGesture:)];
            lp2.minimumPressDuration = 0.5;
            lp2.allowableMovement = 15; // 1.3.4: tai nghe lớp ngoài nới độ trôi hơn (ngón cái ấn từ ngoài rìa)
            lp2.cancelsTouchesInView = NO;
            lp2.delegate = gInAppHandler;
            [host addGestureRecognizer:lp2];
            ZUSLog(@"ấn-giữ tab: đã gắn thêm tai nghe ấn-giữ lên lớp ngoài %@ (gốc %@)", NSStringFromClass([host class]), NSStringFromClass([tabBar class]));
        }
        gTabGestureInstalled = YES;
    } @catch (NSException *e) {
        ZUSLog(@"lỗi khi gắn ấn-giữ thanh tab: %@", e.name);
    }
}


// ----- 1.3.0: ẩn tab Khám phá / Nhật ký (dạng option) -----
// Yêu cầu của anh: KHÔNG ẩn mặc định — mỗi tab có công tắc riêng, chỉ ẩn
// khi anh tự bật. Cách làm: giữ danh sách tab gốc đầy đủ nhất từng thấy,
// khi có công tắc bật thì lọc bỏ tab Khám phá (TabDiscoverConnector...) /
// Nhật ký (ZATimelineConnector...) khỏi tab bar; tắt hết thì khôi phục
// nguyên danh sách gốc.
static __weak UITabBarController *gZUSTabCtl = nil;
static NSArray *gZUSTabOrigVCs = nil;
static NSString *gZUSTabAppliedState = nil;

// 1.4.8: phép lọc tab tách thành hàm dùng chung — bản cũ nằm lồng
// trong ZUSApplyTabHiding; nay móc gán-tab (bên dưới) cũng dùng để
// hai đường lọc không bao giờ lệch nhau.
static BOOL ZUSTabVCHidden(UIViewController *vc) {
    UIViewController *top = vc;
    if ([vc isKindOfClass:[UINavigationController class]]) top = ((UINavigationController *)vc).topViewController ?: vc;
    NSString *cn = [NSString stringWithFormat:@"%@ %@", NSStringFromClass([vc class]), NSStringFromClass([top class])];
    return (gHideTabDiscover && [cn containsString:@"Discover"]) ||
           (gHideTabTimeline && [cn containsString:@"Timeline"]);
}

static NSArray *ZUSFilteredTabVCs(NSArray *vcs, int *hiddenOut) {
    NSMutableArray *keep = [NSMutableArray array];
    int hidden = 0;
    for (UIViewController *vc in vcs) {
        if (ZUSTabVCHidden(vc)) hidden++; else [keep addObject:vc];
    }
    if (hiddenOut) *hiddenOut = hidden;
    return keep;
}

static void ZUSApplyTabHiding(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        @try {
            UIWindow *win = nil;
            for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
                if (![scene isKindOfClass:[UIWindowScene class]]) continue;
                for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w.isKeyWindow) { win = w; break; }
                if (win) break;
            }
            UIViewController *root = win.rootViewController;
            if (![root isKindOfClass:[UITabBarController class]]) return;
            UITabBarController *tbc = (UITabBarController *)root;
            if (gZUSTabCtl != tbc) { gZUSTabCtl = tbc; gZUSTabOrigVCs = nil; gZUSTabAppliedState = nil; }
            if (!gHideTabDiscover && !gHideTabTimeline) {
                if (gZUSTabOrigVCs && tbc.viewControllers.count != gZUSTabOrigVCs.count) {
                    tbc.viewControllers = gZUSTabOrigVCs;
                    ZUSLog(@"ẩn tab: đã khôi phục đủ %lu tab", (unsigned long)gZUSTabOrigVCs.count);
                }
                if (tbc.viewControllers.count) gZUSTabOrigVCs = tbc.viewControllers;
                gZUSTabAppliedState = @"none";
                return;
            }
            if (!gZUSTabOrigVCs || tbc.viewControllers.count > gZUSTabOrigVCs.count) gZUSTabOrigVCs = tbc.viewControllers;
            if (!gZUSTabOrigVCs.count) return;
            NSString *state = [NSString stringWithFormat:@"d%d-t%d", gHideTabDiscover, gHideTabTimeline];
            if ([state isEqualToString:gZUSTabAppliedState] && tbc.viewControllers.count != gZUSTabOrigVCs.count) return;
            int hidden = 0;
            NSArray *keep = ZUSFilteredTabVCs(gZUSTabOrigVCs, &hidden);
            if (hidden == 0) { gZUSTabAppliedState = state; return; }
            if (!keep.count) { ZUSLog(@"ẩn tab: KHÔNG áp dụng — lọc xong không còn tab nào"); return; }
            UIViewController *sel = tbc.selectedViewController;
            tbc.viewControllers = keep;
            if (sel && ![keep containsObject:sel]) tbc.selectedIndex = 0;
            gZUSTabAppliedState = state;
            ZUSLog(@"ẩn tab: đã ẩn %d tab (Khám phá=%d, Nhật ký=%d) — còn %lu tab", hidden, gHideTabDiscover, gHideTabTimeline, (unsigned long)keep.count);
        } @catch (NSException *e) { ZUSLog(@"ẩn tab: lỗi áp dụng: %@", e.name); }
    });
}

// 1.4.8: móc ngay lúc Zalo GÁN danh sách tab cho thanh tab chính —
// lọc TRƯỚC khi danh sách tới tay hàm gốc, tab thừa không bao giờ
// được hiển thị. Vá đúng lỗi anh báo: mở lạnh thì tab hiện nguyên
// rồi mới ẩn, vì đường áp cũ chỉ chạy lúc nạp cài đặt (khi đó thanh
// tab chưa dựng) và hai mốc hẹn +9s/+26s trong %ctor. Hai mốc hẹn
// vẫn giữ làm lưới dự phòng; đường gạt công tắc trong app vẫn qua
// ZUSApplyTabHiding như cũ. Nhận diện thanh tab chính: là root của
// cửa sổ khoá, hoặc trong danh sách có VC dạng Connector (đặc trưng
// các tab chính của Zalo).
static void *gTabSetVCsOrig = NULL;

static void ZUSTabSetVCsHook(__unsafe_unretained id self, SEL _cmd, NSArray *vcs) {
    void *orig = gTabSetVCsOrig;
    if (!orig) return;
    if ((gHideTabDiscover || gHideTabTimeline) && [vcs isKindOfClass:[NSArray class]] && vcs.count) {
        BOOL isMain = NO;
        UIWindow *win = nil;
        for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
            if (![scene isKindOfClass:[UIWindowScene class]]) continue;
            for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w.isKeyWindow) { win = w; break; }
            if (win) break;
        }
        if (win.rootViewController == self) isMain = YES;
        if (!isMain) {
            for (UIViewController *vc in vcs) {
                if ([NSStringFromClass([vc class]) containsString:@"Connector"]) { isMain = YES; break; }
            }
        }
        if (isMain) {
            int hidden = 0;
            NSArray *keep = ZUSFilteredTabVCs(vcs, &hidden);
            if (hidden > 0 && keep.count) {
                gZUSTabCtl = (UITabBarController *)self;
                gZUSTabOrigVCs = vcs;
                gZUSTabAppliedState = [NSString stringWithFormat:@"d%d-t%d", gHideTabDiscover, gHideTabTimeline];
                ZUSLog(@"ẩn tab: lọc ngay lúc Zalo gán tab (chưa kịp hiện) — ẩn %d, còn %lu", hidden, (unsigned long)keep.count);
                ((void (*)(__unsafe_unretained id, SEL, NSArray *))orig)(self, _cmd, keep);
                return;
            }
        }
    }
    ((void (*)(__unsafe_unretained id, SEL, NSArray *))orig)(self, _cmd, vcs);
}

static void ZUSInstallTabHideHook(void) {
    static BOOL done = NO;
    if (done) return;
    done = YES;
    if (!class_getInstanceMethod([UITabBarController class], @selector(setViewControllers:))) return;
    MSHookMessageEx([UITabBarController class], @selector(setViewControllers:), (IMP)ZUSTabSetVCsHook, (IMP *)&gTabSetVCsOrig);
    if (gTabSetVCsOrig) ZUSLog(@"ẩn tab: đã móc gán danh sách tab của thanh tab (lọc trước khi hiện)");
}

// ----- 1.1.5: cảnh báo link đáng ngờ (tính năng dò — ghi log mọi URL gặp
// được để hiệu chỉnh; chỉ bật cảnh báo khi anh gạt công tắc riêng) -----
static NSMutableDictionary *gLinkOrigs = nil;
static NSMutableSet *gLinkAlerted = nil;
static int gLinkLogCount = 0;
static int gLinkAlertCount = 0;

static void ZUSPresentAlertTop(NSString *title, NSString *msg) {
    UIWindow *win = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w.isKeyWindow) { win = w; break; }
        if (win) break;
    }
    UIViewController *vc = win.rootViewController;
    if (!vc) return;
    while (vc.presentedViewController) vc = vc.presentedViewController;
    UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [vc presentViewController:a animated:YES completion:nil];
}

static NSString *ZUSSuspiciousReason(NSURL *url) {
    NSString *host = [[url host] lowercaseString];
    if (!host.length) return nil;
    static NSArray *shorteners = nil;
    if (!shorteners) shorteners = @[@"bit.ly", @"tinyurl.com", @"t.co", @"rutgon.me", @"s.id", @"bom.so", @"tiny.cc", @"is.gd", @"cutt.ly", @"rb.gy"];
    for (NSString *sh in shorteners)
        if ([host isEqualToString:sh] || [host hasSuffix:[@"." stringByAppendingString:sh]])
            return @"link rút gọn — không thấy đích đến thật";
    static NSArray *brands = nil;
    if (!brands) brands = @[@"vietcombank", @"techcombank", @"mbbank", @"bidv", @"agribank", @"vpbank", @"sacombank", @"vietinbank", @"zalopay", @"momo", @"tpbank", @"acb"];
    static NSArray *official = nil;
    if (!official) official = @[@"vietcombank.com.vn", @"techcombank.com.vn", @"mbbank.com.vn", @"bidv.com.vn", @"agribank.com.vn", @"vpbank.com.vn", @"sacombank.com.vn", @"vietinbank.vn", @"zalopay.vn", @"momo.vn", @"tpbank.com.vn", @"acb.com.vn", @"zalo.me", @"zaloapp.com", @"chat.zalo.me"];
    for (NSString *o in official)
        if ([host isEqualToString:o] || [host hasSuffix:[@"." stringByAppendingString:o]]) return nil;
    for (NSString *b in brands)
        if ([host containsString:b]) return @"tên miền nhái thương hiệu ngân hàng/ví";
    if ([host containsString:@"zalo"]) return @"tên miền nhái Zalo";
    return nil;
}

static void ZUSScanStringForLinks(NSString *str) {
    if (!str.length || str.length > 4000) return;
    static NSDataDetector *det = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ det = [NSDataDetector dataDetectorWithTypes:NSTextCheckingTypeLink error:nil]; });
    if (!det) return;
    NSArray *matches = [det matchesInString:str options:0 range:NSMakeRange(0, str.length)];
    for (NSTextCheckingResult *m in matches) {
        NSURL *url = m.URL;
        if (!url) continue;
        if (gLinkLogCount < 20) {
            gLinkLogCount++;
            ZUSLog(@"link: thấy %@ (lần %d)", url.absoluteString, gLinkLogCount);
        }
        NSString *reason = ZUSSuspiciousReason(url);
        if (!reason || !gLinkWarning) continue;
        if (!gLinkAlerted) gLinkAlerted = [NSMutableSet set];
        if ([gLinkAlerted containsObject:url.absoluteString] || gLinkAlertCount >= 5) continue;
        [gLinkAlerted addObject:url.absoluteString];
        gLinkAlertCount++;
        ZUSLog(@"link: ĐÁNG NGỜ %@ — %@", url.absoluteString, reason);
        NSString *msg = [NSString stringWithFormat:@"%@\n\nLý do: %@.\nKiểm tra kỹ trước khi mở hoặc nhập thông tin.", url.absoluteString, reason];
        dispatch_async(dispatch_get_main_queue(), ^{ ZUSPresentAlertTop(@"Cảnh báo link đáng ngờ", msg); });
    }
}

static void ZUSScanObjectForLinks(__unsafe_unretained id obj) {
    if (!obj) return;
    if ([obj isKindOfClass:[NSString class]]) { ZUSScanStringForLinks((NSString *)obj); return; }
    static NSArray *keys = nil;
    if (!keys) keys = @[@"content", @"text", @"message", @"messageText", @"link", @"url", @"href", @"displayUrl", @"displayURL", @"title", @"desc"];
    for (NSString *k in keys) {
        id v = nil;
        @try { v = [obj valueForKey:k]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]]) ZUSScanStringForLinks(v);
    }
}

// Hàm thay thế riêng cho móc dò link: luôn gọi bản gốc trước (giữ nguyên
// giá trị trả), rồi mới quét đối tượng tin nhắn + đối tượng parser.
static long long ZUSLinkHook(__unsafe_unretained id self, SEL _cmd, void *a1, void *a2, void *a3) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    NSArray *rec = gLinkOrigs[key];
    if (!rec) return 0;
    void *orig = [rec[0] pointerValue];
    int argc = [rec[1] intValue];
    long long r = 0;
    if (orig) {
        switch (argc) {
            case 0: r = ((long long (*)(__unsafe_unretained id, SEL))orig)(self, _cmd); break;
            case 1: r = ((long long (*)(__unsafe_unretained id, SEL, void *))orig)(self, _cmd, a1); break;
            case 2: r = ((long long (*)(__unsafe_unretained id, SEL, void *, void *))orig)(self, _cmd, a1, a2); break;
            default: r = ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *))orig)(self, _cmd, a1, a2, a3); break;
        }
    }
    @try {
        if (gLinkWarning || gDebug) {
            if (argc >= 1 && a1) ZUSScanObjectForLinks((__bridge id)a1);
            ZUSScanObjectForLinks(self);
        }
    } @catch (NSException *e) {}
    return r;
}

static void ZUSInstallLinkHooks(void) {
    // 1.3.4: chống lắp trùng — nhánh Lite trong ZUSPrefsChanged có thể gọi
    // lại khi người dùng bật cảnh báo link giữa chừng.
    static BOOL sLinkInstallDone = NO;
    if (sLinkInstallDone) return;
    sLinkInstallDone = YES;
    if (!gLinkOrigs) gLinkOrigs = [NSMutableDictionary dictionary];
    // 1.3.0 tim lop bang objc_getClass(ten tran): LinkTableItem va
    // TextTableItem khong ton tai duoi ten do (lop Swift mang tien to
    // module trong ten runtime) nen khong moc nao cham duoc dung lop.
    // V2 tim theo ten cuoi trong danh sach lop + census lop *Link*.
    @try {
        unsigned cc = 0;
        Class *all = objc_copyClassList(&cc);
        int census = 0;
        for (unsigned i = 0; i < cc && census < 20; i++) {
            if (!ZUSClassIsZaloImage(all[i])) continue;
            NSString *shortN = ZUSClassShortName(all[i]);
            if (![[shortN lowercaseString] containsString:@"link"]) continue;
            unsigned mc = 0;
            Method *ml = class_copyMethodList(all[i], &mc);
            free(ml);
            ZUSLog(@"link: census lớp %@ (tên đầy đủ %@) — %d hàm", shortN, NSStringFromClass(all[i]), mc);
            census++;
        }
        free(all);
    } @catch (NSException *e) {}
    const char *names[] = {"MessageTableItem", "TextTableItem", "LinkTableItem", "PhotoTableItem", "VideoTableItem", "StickerTableItem"};
    int total = 0;
    for (int ci = 0; ci < 6; ci++) {
        NSString *want = @(names[ci]);
        NSMutableArray *matches = [NSMutableArray array];
        ZUSCollectClassesNamed(want, matches);
        if (!matches.count) { ZUSLog(@"link: KHÔNG thấy lớp tên %@ trong danh sách lớp", want); continue; }
        BOOL isLinkClass = (ci == 2);
        for (Class cls in matches) {
            unsigned mc = 0;
            Method *ml = class_copyMethodList(cls, &mc);
            int classHooks = 0;
            for (unsigned i = 0; i < mc; i++) {
                Method m = ml[i];
                NSString *sn = NSStringFromSelector(method_getName(m));
                NSString *low = [sn lowercaseString];
                if ([low containsString:@"undo"]) continue;
                BOOL nameHit = isLinkClass || [low containsString:@"link"] || [low containsString:@"url"] ||
                               [low containsString:@"parser"] || [low containsString:@"parse"];
                if (!nameHit) continue;
                int argc = (int)method_getNumberOfArguments(m) - 2;
                if (argc < 0 || argc > 3) continue;
                if (!ZUSEncodingIsSafeN(m, argc)) continue;
                NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(cls), sn];
                if (gLinkOrigs[key]) continue;
                void *orig = NULL;
                MSHookMessageEx(cls, method_getName(m), (IMP)ZUSLinkHook, (IMP *)&orig);
                if (orig) { gLinkOrigs[key] = @[[NSValue valueWithPointer:orig], @(argc)]; total++; classHooks++; ZUSLog(@"link: đã gắn móc dò %@.%@", NSStringFromClass(cls), sn); }
            }
            free(ml);
            ZUSLog(@"link: lớp %@ — %d hàm, gắn %d móc", NSStringFromClass(cls), mc, classHooks);
        }
    }
    ZUSLog(@"link: tổng %d móc dò link", total);
}


// ----- 1.1.7: tải media về thư viện Ảnh + dịch tin nhắn -----
// ----- 1.3.0: lưu ảnh đại diện / ảnh bìa của đoạn chat đang mở -----
// Nguồn link: (1) mô hình đoạn chat đang mở — thử các khoá avatar/bìa phổ
// biến và ghi log toàn bộ thuộc tính của mô hình để vòng sau chốt đúng tên
// trường; (2) mốc danh bạ / bản sao lưu gần nhất (trường avatar của
// BuddyEntity đã kiểm chứng trên máy). Tải về qua đúng đường tải media
// sẵn có (lưu vào Ảnh, hỏng thì mở bảng chia sẻ).
static NSString *ZUSFirstURLForKeys(id obj, NSArray *keys) {
    for (NSString *k in keys) {
        id v = nil;
        @try { v = [obj valueForKey:k]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]] && [v hasPrefix:@"http"]) return v;
        if ([v isKindOfClass:[NSURL class]]) return [v absoluteString];
    }
    return nil;
}

static void ZUSSaveAvatarCover(UIViewController *fromVC) {
    @try {
        NSMutableArray *found = [NSMutableArray array];
        id model = gZUSCurrentModel;
        if (model) {
            static BOOL propsLogged = NO;
            if (!propsLogged) {
                propsLogged = YES;
                NSMutableArray *props = [NSMutableArray array];
                unsigned pc = 0;
                objc_property_t *pl = class_copyPropertyList(object_getClass(model), &pc);
                for (unsigned i = 0; i < pc; i++) [props addObject:@(property_getName(pl[i]))];
                free(pl);
                ZUSLog(@"lưu avatar/bìa: mô hình đoạn chat %@ — thuộc tính: %@", NSStringFromClass(object_getClass(model)), [props componentsJoinedByString:@", "]);
            }
            NSString *av = ZUSFirstURLForKeys(model, @[@"avatarurl", @"avatarURL", @"avatarUrl", @"avatar", @"avatarPath", @"pictureUrl", @"photoUrl"]);
            if (av) [found addObject:@{@"label": @"Ảnh đại diện", @"url": av}];
            NSString *cv = ZUSFirstURLForKeys(model, @[@"bgavatarurl", @"coverURL", @"coverUrl", @"cover", @"coverPhoto", @"backgroundURL", @"backgroundUrl", @"bannerUrl"]);
            if (cv) [found addObject:@{@"label": @"Ảnh bìa", @"url": cv}];
        }
        BOOL hasAvatar = NO;
        for (NSDictionary *f in found) if ([f[@"label"] isEqualToString:@"Ảnh đại diện"]) hasAvatar = YES;
        if (!hasAvatar && gZUSCurrentThreadID.length) {
            NSArray *friends = nil;
            id snap = ZUSReadObject(ZUS_KEY_FRIENDSNAP);
            if ([snap isKindOfClass:[NSDictionary class]] && [snap[@"friends"] isKindOfClass:[NSArray class]]) friends = snap[@"friends"];
            if (!friends) {
                NSArray *files = ZUSBackupFileList();
                if (files.count) {
                    NSData *d = [NSData dataWithContentsOfFile:files[0]];
                    id p = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
                    if ([p isKindOfClass:[NSArray class]]) friends = p;
                }
            }
            for (NSDictionary *fd in friends) {
                if ([fd[@"id"] isEqualToString:gZUSCurrentThreadID] && [fd[@"avatar"] length]) {
                    [found addObject:@{@"label": @"Ảnh đại diện", @"url": fd[@"avatar"]}];
                    break;
                }
            }
        }
        if (!found.count) {
            ZUSLog(@"lưu avatar/bìa: chưa tìm được link nào cho đoạn %@ (model %@)", gZUSCurrentThreadID, model ? NSStringFromClass(object_getClass(model)) : @"(không có)");
            UIAlertController *a = [UIAlertController alertControllerWithTitle:@"ZUS"
                message:@"Chưa tìm được link ảnh đại diện / ảnh bìa của đoạn chat này. Em đã ghi log các thuộc tính của mô hình đoạn chat — anh gửi ZUS.log cho em để chốt đúng tên trường ở vòng sau." preferredStyle:UIAlertControllerStyleAlert];
            [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [fromVC presentViewController:a animated:YES completion:nil];
            return;
        }
        for (NSDictionary *f in found) {
            ZUSLog(@"lưu avatar/bìa: %@ -> %@", f[@"label"], f[@"url"]);
            ZUSDownloadMedia(f[@"url"], NO, fromVC);
        }
    } @catch (NSException *e) { ZUSLog(@"lưu avatar/bìa: lỗi: %@", e.name); }
}

static void ZUSDownloadMedia(NSString *urlStr, BOOL isVideo, UIViewController *fromVC) {
    NSURL *url = [NSURL URLWithString:urlStr];
    if (!url) return;
    ZUSLog(@"tải media: bắt đầu %@ (%@)", urlStr, isVideo ? @"video" : @"ảnh");
    NSURLSessionDownloadTask *task = [[NSURLSession sharedSession] downloadTaskWithURL:url completionHandler:^(NSURL *loc, NSURLResponse *resp, NSError *err) {
        if (err || !loc) {
            ZUSLog(@"tải media: LỖI %@", err.localizedDescription);
            dispatch_async(dispatch_get_main_queue(), ^{ ZUSPresentAlertTop(@"Tải media", @"Tải không thành công — kiểm tra mạng rồi thử lại."); });
            return;
        }
        NSString *ext = isVideo ? @"mp4" : (url.pathExtension.length ? url.pathExtension : @"jpg");
        NSString *dest = [NSTemporaryDirectory() stringByAppendingPathComponent:[NSString stringWithFormat:@"ZUS-%@.%@", NSUUID.UUID.UUIDString, ext]];
        [[NSFileManager defaultManager] moveItemAtPath:loc.path toPath:dest error:nil];
        [PHPhotoLibrary requestAuthorizationForAccessLevel:PHAccessLevelAddOnly handler:^(PHAuthorizationStatus st) {
            if (st == PHAuthorizationStatusAuthorized || st == PHAuthorizationStatusLimited) {
                [[PHPhotoLibrary sharedPhotoLibrary] performChanges:^{
                    if (isVideo) [PHAssetChangeRequest creationRequestForAssetFromVideoAtFileURL:[NSURL fileURLWithPath:dest]];
                    else [PHAssetChangeRequest creationRequestForAssetFromImageAtFileURL:[NSURL fileURLWithPath:dest]];
                } completionHandler:^(BOOL ok, NSError *e2) {
                    ZUSLog(@"tải media: lưu vào Ảnh %@", ok ? @"OK" : (e2.localizedDescription ?: @"trượt"));
                    dispatch_async(dispatch_get_main_queue(), ^{ ZUSPresentAlertTop(@"Tải media", ok ? @"Đã lưu vào thư viện Ảnh." : @"Không lưu được vào thư viện Ảnh."); });
                }];
            } else {
                dispatch_async(dispatch_get_main_queue(), ^{
                    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:@[[NSURL fileURLWithPath:dest]] applicationActivities:nil];
                    av.popoverPresentationController.sourceView = fromVC.view;
                    [fromVC presentViewController:av animated:YES completion:nil];
                });
            }
        }];
    }];
    [task resume];
}

static void ZUSTranslateText(NSString *text) {
    NSString *q = [text stringByAddingPercentEncodingWithAllowedCharacters:[NSCharacterSet URLQueryAllowedCharacterSet]];
    NSString *u = [NSString stringWithFormat:@"https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl=vi&dt=t&q=%@", q];
    ZUSLog(@"dịch: gửi dịch %lu ký tự", (unsigned long)text.length);
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithURL:[NSURL URLWithString:u] completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
        NSString *out = nil;
        if (data) {
            id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            if ([json isKindOfClass:[NSArray class]] && [json count] && [json[0] isKindOfClass:[NSArray class]]) {
                NSMutableString *acc = [NSMutableString string];
                for (id seg in json[0])
                    if ([seg isKindOfClass:[NSArray class]] && [seg count] && [seg[0] isKindOfClass:[NSString class]]) [acc appendString:seg[0]];
                if (acc.length) out = acc;
            }
        }
        ZUSLog(@"dịch: %@", out ? @"có kết quả" : @"KHÔNG có kết quả");
        dispatch_async(dispatch_get_main_queue(), ^{
            ZUSPresentAlertTop(@"Dịch tin nhắn", out ?: [NSString stringWithFormat:@"Không dịch được (mạng hoặc định dạng lạ).\n\nNguyên văn: %@", text]);
        });
    }];
    [task resume];
}


// ----- 1.3.0: luồng cuộc gọi — chặn cuộc gọi giữ bạn bè + xác nhận khi gọi -----
// Điểm bám đã có bằng chứng từ log ứng viên 1.0.3 của chính máy anh:
// RMIncomingAlertAction.executeActionWithThreadId:toMuteCall:profileInfo:
// dataUpdateHandler: — hành động "báo cuộc gọi đến". Mọi móc ở phần này
// đều qua cổng kiểm chữ ký lúc chạy: chữ ký lạ thì chỉ ghi log, không lắp.

static UIViewController *ZUSTopVC(void) {
    UIWindow *win = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w.isKeyWindow) { win = w; break; }
        if (win) break;
    }
    UIViewController *vc = win.rootViewController;
    if (!vc) return nil;
    while (vc.presentedViewController) vc = vc.presentedViewController;
    if ([vc isKindOfClass:[UINavigationController class]]) vc = ((UINavigationController *)vc).topViewController ?: vc;
    else if ([vc isKindOfClass:[UITabBarController class]]) {
        vc = ((UITabBarController *)vc).selectedViewController ?: vc;
        if ([vc isKindOfClass:[UINavigationController class]]) vc = ((UINavigationController *)vc).topViewController ?: vc;
        while (vc.presentedViewController) vc = vc.presentedViewController;
    }
    return vc;
}

static BOOL gCallProbed = NO;
static void ZUSProbeCallFlow(void) {
    if (gCallProbed) return;
    gCallProbed = YES;
    @try {
        int total = 0;
        unsigned cc = 0;
        Class *classes = objc_copyClassList(&cc);
        for (unsigned i = 0; i < cc && total < 160; i++) {
            NSString *cn = NSStringFromClass(classes[i]);
            NSString *low = [cn lowercaseString];
            if (![low containsString:@"call"]) continue;
            if (!([low containsString:@"manager"] || [low containsString:@"controller"] || [low containsString:@"service"] ||
                  [low containsString:@"handler"] || [low containsString:@"action"] || [low containsString:@"alert"] ||
                  [low containsString:@"processor"] || [low containsString:@"helper"])) continue;
            unsigned mc = 0;
            Method *ml = class_copyMethodList(classes[i], &mc);
            for (unsigned j = 0; j < mc && total < 160; j++) {
                NSString *sn = NSStringFromSelector(method_getName(ml[j]));
                NSString *sl = [sn lowercaseString];
                if ([sl containsString:@"incoming"] || [sl containsString:@"receive"] || [sl containsString:@"decline"] ||
                    [sl containsString:@"reject"] || [sl containsString:@"busy"] || [sl containsString:@"answer"] ||
                    [sl containsString:@"startcall"] || [sl containsString:@"makecall"] || [sl containsString:@"voicecall"] ||
                    [sl containsString:@"videocall"] || [sl containsString:@"showcall"] || [sl containsString:@"presentcall"]) {
                    ZUSLog(@"cuộc gọi: ứng viên %@.%@ enc=%s", cn, sn, method_getTypeEncoding(ml[j]));
                    total++;
                }
            }
            free(ml);
        }
        free(classes);
        ZUSLog(@"cuộc gọi: dò xong — %d ứng viên luồng cuộc gọi", total);
        Class rm = objc_getClass("RMIncomingAlertAction");
        if (rm) {
            SEL es = sel_registerName("executeActionWithThreadId:toMuteCall:profileInfo:dataUpdateHandler:");
            Method m = class_getInstanceMethod(rm, es);
            ZUSLog(@"cuộc gọi: RMIncomingAlertAction.execute... %@ enc=%s", m ? @"CÓ" : @"KHÔNG THẤY", m ? method_getTypeEncoding(m) : "-");
        } else {
            ZUSLog(@"cuộc gọi: không thấy lớp RMIncomingAlertAction");
        }
    } @catch (NSException *e) { ZUSLog(@"cuộc gọi: lỗi dò: %@", e.name); }
}

static void ZUSTryDeclineCall(NSString *tid, __unsafe_unretained id actionSelf) {
    @try {
        NSArray *needles = @[@"decline", @"reject", @"endcall", @"hangup", @"busy"];
        if (actionSelf) {
            Class cls = object_getClass(actionSelf);
            unsigned mc = 0;
            Method *ml = class_copyMethodList(cls, &mc);
            for (unsigned i = 0; i < mc; i++) {
                NSString *sn = NSStringFromSelector(method_getName(ml[i]));
                NSString *sl = [sn lowercaseString];
                BOOL hit = NO;
                for (NSString *n in needles) if ([sl containsString:n]) { hit = YES; break; }
                if (!hit) continue;
                int argc = (int)method_getNumberOfArguments(ml[i]) - 2;
                ZUSLog(@"chặn cuộc gọi: ứng viên từ chối %@.%@ (argc %d, enc %s)", NSStringFromClass(cls), sn, argc, method_getTypeEncoding(ml[i]));
                if (argc == 0) {
                    ((void (*)(id, SEL))objc_msgSend)(actionSelf, method_getName(ml[i]));
                    ZUSLog(@"chặn cuộc gọi: đã gọi %@.%@ để báo bận cho %@", NSStringFromClass(cls), sn, tid);
                    free(ml);
                    return;
                }
            }
            free(ml);
        }
        ZUSLog(@"chặn cuộc gọi: chưa tìm thấy đường từ chối không tham số — chế độ MÁY BẬN tạm hoạt động như IM LẶNG ở bản này");
    } @catch (NSException *e) { ZUSLog(@"chặn cuộc gọi: lỗi thử từ chối: %@", e.name); }
}

static void (*gOrigIncomingAlert)(__unsafe_unretained id, SEL, __unsafe_unretained id, BOOL, __unsafe_unretained id, void *) = NULL;

static void ZUSIncomingAlertHook(__unsafe_unretained id self, SEL _cmd, __unsafe_unretained id threadId, BOOL toMute, __unsafe_unretained id profileInfo, void *handler) {
    NSString *tid = [threadId isKindOfClass:[NSString class]] ? (NSString *)threadId : [threadId description];
    static int pinfoLog = 0;
    if (pinfoLog++ < 3 && profileInfo) {
        NSMutableArray *props = [NSMutableArray array];
        unsigned pc = 0;
        objc_property_t *pl = class_copyPropertyList(object_getClass(profileInfo), &pc);
        for (unsigned i = 0; i < pc; i++) [props addObject:@(property_getName(pl[i]))];
        free(pl);
        ZUSLog(@"chặn cuộc gọi: cuộc gọi đến — threadId=%@, profileInfo lớp %@, thuộc tính: %@", tid, NSStringFromClass(object_getClass(profileInfo)), [props componentsJoinedByString:@", "]);
    }
    int mode = 0;
    @try {
        id v = tid ? gCallBlock[tid] : nil;
        if ([v isKindOfClass:[NSNumber class]]) mode = [v intValue];
    } @catch (NSException *e) {}
    if (mode == 1) {
        ZUSLog(@"chặn cuộc gọi: NUỐT báo cuộc gọi đến từ %@ (IM LẶNG) — máy không chuông, không hiện; bên kia vẫn nghe đổ chuông", tid);
        return;
    }
    if (mode == 2) {
        ZUSLog(@"chặn cuộc gọi: NUỐT báo cuộc gọi đến từ %@ (MÁY BẬN) — thử đường từ chối", tid);
        ZUSTryDeclineCall(tid, self);
        return;
    }
    if (gOrigIncomingAlert) gOrigIncomingAlert(self, _cmd, threadId, toMute, profileInfo, handler);
}


// ----- 1.3.2: chặn cuộc gọi qua executeActionWithItem:context: -----
static void (*gOrigIncomingItem)(__unsafe_unretained id, SEL, __unsafe_unretained id, __unsafe_unretained id) = NULL;

static void ZUSIncomingItemHook(__unsafe_unretained id self, SEL _cmd, __unsafe_unretained id item, __unsafe_unretained id context) {
    static int probe = 0;
    NSString *tid = nil;
    @try {
        NSArray *keys = @[@"threadId", @"threadID", @"conversationId", @"conversationID", @"userId", @"userID", @"uid", @"fromUserId", @"fromId", @"senderId", @"callerId", @"id"];
        tid = ZUSStringField(item, keys);
        if (!tid.length) tid = ZUSStringField(context, keys);
        if (probe < 3) {
            NSMutableArray *props = [NSMutableArray array];
            unsigned pc = 0;
            objc_property_t *pl = item ? class_copyPropertyList(object_getClass(item), &pc) : NULL;
            for (unsigned i = 0; i < pc; i++) [props addObject:@(property_getName(pl[i]))];
            free(pl);
            NSMutableArray *cprops = [NSMutableArray array];
            unsigned cc2 = 0;
            objc_property_t *pl2 = context ? class_copyPropertyList(object_getClass(context), &cc2) : NULL;
            for (unsigned i = 0; i < cc2; i++) [cprops addObject:@(property_getName(pl2[i]))];
            free(pl2);
            ZUSLog(@"chặn cuộc gọi: cuộc gọi đến (đường item) — item lớp %@ (thuộc tính: %@), context lớp %@ (thuộc tính: %@), mã đoạn trích được: %@",
                   item ? NSStringFromClass(object_getClass(item)) : @"(nil)", [props componentsJoinedByString:@", "],
                   context ? NSStringFromClass(object_getClass(context)) : @"(nil)", [cprops componentsJoinedByString:@", "],
                   tid.length ? tid : @"(chưa trích được)");
        }
    } @catch (NSException *e) {}
    if (probe < 3) probe++;
    int mode = 0;
    @try {
        id v = tid.length ? gCallBlock[tid] : nil;
        if ([v isKindOfClass:[NSNumber class]]) mode = [v intValue];
    } @catch (NSException *e) {}
    if (mode == 1) {
        ZUSLog(@"chặn cuộc gọi: NUỐT cuộc gọi đến từ %@ (IM LẶNG, đường item) — máy không chuông, không hiện", tid);
        return;
    }
    if (mode == 2) {
        ZUSLog(@"chặn cuộc gọi: NUỐT cuộc gọi đến từ %@ (MÁY BẬN, đường item) — thử đường từ chối", tid);
        ZUSTryDeclineCall(tid, self);
        return;
    }
    if (gOrigIncomingItem) gOrigIncomingItem(self, _cmd, item, context);
}

static BOOL gCallBlockInstalled = NO;
static void ZUSInstallCallBlock(void) {
    if (gCallBlockInstalled) return;
    @try {
        SEL es = sel_registerName("executeActionWithThreadId:toMuteCall:profileInfo:dataUpdateHandler:");
        // 1.3.0: objc_getClass tra ve mot lop khong co ham nay, trong khi
        // log ung vien 1.0.3 tung thay no — co the co nhieu lop trung ten
        // (binary chinh + framework nhung) hoac ham nam o lop khac. V2
        // liet ke MOI lop trung ten, dump danh sach ham cua tung lop vao
        // log, va moc vao lop nao co dung selector; chua thay thi thu lai.
        NSMutableArray *matches = [NSMutableArray array];
        ZUSCollectClassesNamed(@"RMIncomingAlertAction", matches);
        if (!matches.count) { ZUSLog(@"chặn cuộc gọi: không thấy lớp nào tên RMIncomingAlertAction"); return; }
        static BOOL dumped = NO;
        for (Class cls in matches) {
            Method m = class_getInstanceMethod(cls, es);
            if (!dumped) {
                unsigned mc = 0;
                Method *ml = class_copyMethodList(cls, &mc);
                NSMutableArray *names = [NSMutableArray array];
                for (unsigned i = 0; i < mc; i++) [names addObject:NSStringFromSelector(method_getName(ml[i]))];
                free(ml);
                ZUSLog(@"chặn cuộc gọi: lớp %@ (%@) — %d hàm: %@", NSStringFromClass(cls), ZUSClassIsZaloImage(cls) ? @"image Zalo" : @"image khác", mc, [names componentsJoinedByString:@", "]);
            }
            // 1.3.2: selector THẬT của bản Zalo này — thử trước.
            SEL ns = sel_registerName("executeActionWithItem:context:");
            Method nm = class_getInstanceMethod(cls, ns);
            if (nm) {
                NSString *e2 = [NSString stringWithUTF8String:method_getTypeEncoding(nm) ?: ""];
                char *a0 = method_copyArgumentType(nm, 2);
                char *a1 = method_copyArgumentType(nm, 3);
                BOOL ok2 = [e2 hasPrefix:@"v"] && (int)method_getNumberOfArguments(nm) - 2 == 2 && a0 && a1 && a0[0] == '@' && a1[0] == '@';
                free(a0); free(a1);
                if (ok2) {
                    MSHookMessageEx(cls, ns, (IMP)ZUSIncomingItemHook, (IMP *)&gOrigIncomingItem);
                    gCallBlockInstalled = YES;
                    dumped = YES;
                    ZUSLog(@"chặn cuộc gọi: đã lắp móc vào %@.executeActionWithItem:context: (enc %@)", NSStringFromClass(cls), e2);
                    return;
                }
                ZUSLog(@"chặn cuộc gọi: executeActionWithItem:context: chữ ký lạ (%@) trên %@ — không lắp", e2, NSStringFromClass(cls));
            }
            if (!m) continue;
            NSString *e = [NSString stringWithUTF8String:method_getTypeEncoding(m) ?: ""];
            BOOL ok = [e hasPrefix:@"v"] && ([e containsString:@"B"] || [e containsString:@"c"]) && [e containsString:@"@?"];
            if (!ok) {
                ZUSLog(@"chặn cuộc gọi: chữ ký executeAction lạ (%@) trên %@ — KHÔNG lắp móc chặn ở bản này, chỉ dò", e, NSStringFromClass(cls));
                gCallBlockInstalled = YES;
                dumped = YES;
                return;
            }
            MSHookMessageEx(cls, es, (IMP)ZUSIncomingAlertHook, (IMP *)&gOrigIncomingAlert);
            gCallBlockInstalled = YES;
            dumped = YES;
            ZUSLog(@"chặn cuộc gọi: đã lắp móc vào %@.executeAction... (enc %@)", NSStringFromClass(cls), e);
            return;
        }
        dumped = YES;
        ZUSLog(@"chặn cuộc gọi: %lu lớp tên RMIncomingAlertAction nhưng không lớp nào có executeAction... — sẽ thử lại", (unsigned long)matches.count);
        static int attempts = 0;
        if (++attempts <= 3) {
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(10 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ZUSInstallCallBlock(); });
        }
    } @catch (NSException *e) { ZUSLog(@"chặn cuộc gọi: lỗi lắp: %@", e.name); }
}

// ----- Xác nhận trước khi gọi -----
static NSMutableDictionary *gConfirmOrigs = nil;
// 1.4.5: cờ chống chồng popup — khi một cổng đang giữ cuộc gọi chờ anh
// chọn, các cổng khác bắt gặp cùng cuộc gọi đó thì cho qua thẳng,
// tránh 2 hộp thoại xếp chồng cho 1 lần bấm gọi.
static BOOL gConfirmShowing = NO;
static id gPendSelf = nil;
static SEL gPendSel = NULL;
static id gPendA1 = nil;
static void *gPendOrig = NULL;
static int gPendArgc = 0;

static void ZUSRunPendingCall(void) {
    if (!gPendOrig) return;
    gConfirmShowing = NO;
    void *o = gPendOrig;
    id s = gPendSelf, a = gPendA1;
    SEL c = gPendSel;
    int argc = gPendArgc;
    gPendOrig = NULL; gPendSelf = nil; gPendA1 = nil; gPendSel = NULL;
    if (argc == 1) ((void (*)(id, SEL, id))o)(s, c, a);
    else ((void (*)(id, SEL))o)(s, c);
}

static void ZUSConfirmGate(id self, SEL _cmd, id a1, void *orig, int argc) {
    if (!orig) return;
    if (!gConfirmCall || !gEnabled || !gLicensed) {
        if (argc == 1) ((void (*)(id, SEL, id))orig)(self, _cmd, a1);
        else ((void (*)(id, SEL))orig)(self, _cmd);
        return;
    }
    if (gConfirmShowing) {
        if (argc == 1) ((void (*)(id, SEL, id))orig)(self, _cmd, a1);
        else ((void (*)(id, SEL))orig)(self, _cmd);
        return;
    }
    gPendSelf = self; gPendSel = _cmd; gPendA1 = a1; gPendOrig = orig; gPendArgc = argc;
    gConfirmShowing = YES;
    ZUSLog(@"xác nhận gọi: giữ lại %@.%@ chờ anh xác nhận", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd));
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *vc = ZUSTopVC();
        if (!vc) { ZUSRunPendingCall(); return; }
        NSString *who = gZUSCurrentThreadName.length ? gZUSCurrentThreadName : @"người này";
        UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Xác nhận cuộc gọi"
            message:[NSString stringWithFormat:@"Bắt đầu cuộc gọi với %@?", who] preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:^(UIAlertAction *act) {
            gConfirmShowing = NO;
            gPendOrig = NULL; gPendSelf = nil; gPendA1 = nil; gPendSel = NULL;
            ZUSLog(@"xác nhận gọi: anh đã huỷ cuộc gọi");
        }]];
        [a addAction:[UIAlertAction actionWithTitle:@"Gọi" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) { ZUSRunPendingCall(); }]];
        [vc presentViewController:a animated:YES completion:nil];
    });
}

static void ZUSConfirmHook1(id self, SEL _cmd, id a1) {
    static int fire1 = 0;
    if (++fire1 <= 10) ZUSLog(@"xác nhận gọi: móc 1-tham-số bắt được lần %d: %@.%@ (công tắc %@)", fire1, NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd), gConfirmCall ? @"BẬT" : @"tắt");
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    ZUSConfirmGate(self, _cmd, a1, [gConfirmOrigs[key] pointerValue], 1);
}

static void ZUSConfirmHook0(id self, SEL _cmd) {
    static int fire0 = 0;
    if (++fire0 <= 10) ZUSLog(@"xác nhận gọi: móc 0-tham-số bắt được lần %d: %@.%@ (công tắc %@)", fire0, NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd), gConfirmCall ? @"BẬT" : @"tắt");
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    ZUSConfirmGate(self, _cmd, nil, [gConfirmOrigs[key] pointerValue], 0);
}

// 1.3.1: móc typed cho ứng viên gọi đi dạng 4 tham số (@,q,q,@) —
// ZACallOARouter.makeCallOAToUserId:callType:sourceCall:data: trong log
// 1.3.0 bị cổng chữ ký bỏ qua vì không thuộc dạng 0/1 tham số.
static id gPend4Self = nil;
static SEL gPend4Sel = NULL;
static id gPend4A1 = nil;
static long long gPend4A2 = 0;
static long long gPend4A3 = 0;
static id gPend4A4 = nil;
static void *gPend4Orig = NULL;

static void ZUSRunPendingCall4(void) {
    if (!gPend4Orig) return;
    gConfirmShowing = NO;
    void *o = gPend4Orig;
    id sf = gPend4Self; SEL c = gPend4Sel; id a1 = gPend4A1; long long a2 = gPend4A2, a3 = gPend4A3; id a4 = gPend4A4;
    gPend4Orig = NULL; gPend4Self = nil; gPend4A1 = nil; gPend4A4 = nil; gPend4Sel = NULL;
    ((void (*)(id, SEL, id, long long, long long, id))o)(sf, c, a1, a2, a3, a4);
}

static void ZUSConfirmHook4(id self, SEL _cmd, id a1, long long a2, long long a3, id a4) {
    static int fire4 = 0;
    if (++fire4 <= 10) ZUSLog(@"xác nhận gọi: móc 4-tham-số bắt được lần %d: %@.%@ (công tắc %@)", fire4, NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd), gConfirmCall ? @"BẬT" : @"tắt");
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gConfirmOrigs[key] pointerValue];
    if (!orig) return;
    if (!gConfirmCall || !gEnabled || !gLicensed) {
        ((void (*)(id, SEL, id, long long, long long, id))orig)(self, _cmd, a1, a2, a3, a4);
        return;
    }
    if (gConfirmShowing) {
        ((void (*)(id, SEL, id, long long, long long, id))orig)(self, _cmd, a1, a2, a3, a4);
        return;
    }
    gPend4Self = self; gPend4Sel = _cmd; gPend4A1 = a1; gPend4A2 = a2; gPend4A3 = a3; gPend4A4 = a4; gPend4Orig = orig;
    gConfirmShowing = YES;
    ZUSLog(@"xác nhận gọi: giữ lại %@.%@ (dạng 4 tham số) chờ anh xác nhận", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd));
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *vc = ZUSTopVC();
        if (!vc) { ZUSRunPendingCall4(); return; }
        NSString *who = gZUSCurrentThreadName.length ? gZUSCurrentThreadName : @"người này";
        UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Xác nhận cuộc gọi"
            message:[NSString stringWithFormat:@"Bắt đầu cuộc gọi với %@?", who] preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:^(UIAlertAction *act) {
            gConfirmShowing = NO;
            gPend4Orig = NULL; gPend4Self = nil; gPend4A1 = nil; gPend4A4 = nil; gPend4Sel = NULL;
            ZUSLog(@"xác nhận gọi: anh đã huỷ cuộc gọi");
        }]];
        [a addAction:[UIAlertAction actionWithTitle:@"Gọi" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) { ZUSRunPendingCall4(); }]];
        [vc presentViewController:a animated:YES completion:nil];
    });
}

// 1.4.7: móc typed cho CỬA GỌI ĐI THẬT — ZLCallManager
// .callWithUserId:withCallType:withSource: (3 tham số). Bằng chứng
// log 1.4.5 (máy anh, 27/11 22:57:27): hàm này chạy ĐẦU TIÊN khi
// anh bấm gọi, trước cả dựng màn hình gọi và trước CallKit ~1 giây;
// bản 4 tham số withParams: mà các móc thẳng cũ canh là đường cũ
// không ai đi. Giữ hàm này = giữ ngay vạch xuất phát: hàm gốc chưa
// chạy thì chưa có gì xảy ra, popup hiện ngay trên màn hình chat.
// (Móc CallKit của 1.4.5 đã gỡ khỏi vai trò cổng — nó là chặng sau,
// giữ nó làm popup hiện muộn sau màn hình gọi; từ 1.4.7 nó chỉ còn
// là móc dò trong lưới.)
static id gPend3Self = nil;
static SEL gPend3Sel = NULL;
static id gPend3A1 = nil;
static long long gPend3A2 = 0;
static long long gPend3A3 = 0;
static void *gPend3Orig = NULL;

static void ZUSRunPendingCall3(void) {
    if (!gPend3Orig) return;
    gConfirmShowing = NO;
    void *o = gPend3Orig;
    id sf = gPend3Self; SEL c = gPend3Sel; id a1 = gPend3A1; long long a2 = gPend3A2, a3 = gPend3A3;
    gPend3Orig = NULL; gPend3Self = nil; gPend3A1 = nil; gPend3Sel = NULL;
    ((void (*)(id, SEL, id, long long, long long))o)(sf, c, a1, a2, a3);
}

static void ZUSConfirmHook3(__unsafe_unretained id self, SEL _cmd, __unsafe_unretained id a1, long long a2, long long a3) {
    static int fire3 = 0;
    if (++fire3 <= 10) ZUSLog(@"xác nhận gọi: móc cửa thật bắt được lần %d: %@.%@ (công tắc %@)", fire3, NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd), gConfirmCall ? @"BẬT" : @"tắt");
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gConfirmOrigs[key] pointerValue];
    if (!orig) return;
    if (!gConfirmCall || !gEnabled || !gLicensed) {
        ((void (*)(__unsafe_unretained id, SEL, __unsafe_unretained id, long long, long long))orig)(self, _cmd, a1, a2, a3);
        return;
    }
    if (gConfirmShowing) {
        ((void (*)(__unsafe_unretained id, SEL, __unsafe_unretained id, long long, long long))orig)(self, _cmd, a1, a2, a3);
        return;
    }
    gPend3Self = self; gPend3Sel = _cmd; gPend3A1 = a1; gPend3A2 = a2; gPend3A3 = a3; gPend3Orig = orig;
    gConfirmShowing = YES;
    ZUSLog(@"xác nhận gọi: giữ lại %@.%@ (cửa gọi thật) chờ anh xác nhận", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd));
    dispatch_async(dispatch_get_main_queue(), ^{
        UIViewController *vc = ZUSTopVC();
        if (!vc) { ZUSRunPendingCall3(); return; }
        NSString *who = gZUSCurrentThreadName.length ? gZUSCurrentThreadName : @"người này";
        UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Xác nhận cuộc gọi"
            message:[NSString stringWithFormat:@"Bắt đầu cuộc gọi với %@?", who] preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"Huỷ" style:UIAlertActionStyleCancel handler:^(UIAlertAction *act) {
            gConfirmShowing = NO;
            gPend3Orig = NULL; gPend3Self = nil; gPend3A1 = nil; gPend3Sel = NULL;
            ZUSLog(@"xác nhận gọi: anh đã huỷ cuộc gọi");
        }]];
        [a addAction:[UIAlertAction actionWithTitle:@"Gọi" style:UIAlertActionStyleDefault handler:^(UIAlertAction *act) { ZUSRunPendingCall3(); }]];
        [vc presentViewController:a animated:YES completion:nil];
    });
}

static BOOL gConfirmInstalled = NO;
static void ZUSInstallConfirmCallScan(void) {
    if (gConfirmInstalled) return;
    if (!gConfirmOrigs) gConfirmOrigs = [NSMutableDictionary dictionary];
    @try {
        NSArray *patterns = @[@"startcall", @"makecall", @"callwith", @"startvoicecall", @"startvideocall", @"placecall", @"initiatecall", @"ontapcall", @"callvoip"];
        NSArray *exclude = @[@"set", @"update", @"did", @"will", @"handle", @"receive", @"incoming", @"end", @"stop", @"finish", @"config", @"enable", @"state", @"answer", @"delete", @"fail", @"decline", @"reject"];
        int installed = 0;
        unsigned cc = 0;
        Class *classes = objc_copyClassList(&cc);
        for (unsigned i = 0; i < cc && installed < 4; i++) {
            NSString *cn = NSStringFromClass(classes[i]);
            if (!ZUSClassIsZaloImage(classes[i])) continue;
            NSString *cl = [cn lowercaseString];
            if (![cl containsString:@"chat"] && ![cl containsString:@"call"]) continue;
            unsigned mc = 0;
            Method *ml = class_copyMethodList(classes[i], &mc);
            for (unsigned j = 0; j < mc && installed < 4; j++) {
                Method m = ml[j];
                NSString *sn = NSStringFromSelector(method_getName(m));
                NSString *sl = [sn lowercaseString];
                BOOL hit = NO;
                for (NSString *p in patterns) if ([sl containsString:p]) { hit = YES; break; }
                if (!hit) continue;
                BOOL bad = NO;
                for (NSString *x in exclude) if ([sl containsString:x]) { bad = YES; break; }
                if (bad) continue;
                NSString *e = [NSString stringWithUTF8String:method_getTypeEncoding(m) ?: ""];
                int argc = (int)method_getNumberOfArguments(m) - 2;
                BOOL ok = [e hasPrefix:@"v"] && (argc == 0 || (argc == 1 && [e containsString:@"@"]));
                BOOL is4 = NO;
                if (!ok && argc == 4 && [e hasPrefix:@"v"]) {
                    char *c0 = method_copyArgumentType(m, 2);
                    char *c1 = method_copyArgumentType(m, 3);
                    char *c2 = method_copyArgumentType(m, 4);
                    char *c3 = method_copyArgumentType(m, 5);
                    is4 = c0 && c1 && c2 && c3 && c0[0] == '@' &&
                          (c1[0] == 'q' || c1[0] == 'Q' || c1[0] == 'l' || c1[0] == 'L') &&
                          (c2[0] == 'q' || c2[0] == 'Q' || c2[0] == 'l' || c2[0] == 'L') && c3[0] == '@';
                    free(c0); free(c1); free(c2); free(c3);
                    ok = is4;
                }
                ZUSLog(@"xác nhận gọi: ứng viên %@.%@ enc=%@ — %@", cn, sn, e, ok ? @"SẼ LẮP" : @"bỏ qua (chữ ký không an toàn)");
                if (!ok) continue;
                NSString *key = [NSString stringWithFormat:@"%@|%@", cn, sn];
                if (gConfirmOrigs[key]) continue;
                void *orig = NULL;
                IMP repl = is4 ? (IMP)ZUSConfirmHook4 : ((argc == 1) ? (IMP)ZUSConfirmHook1 : (IMP)ZUSConfirmHook0);
                MSHookMessageEx(classes[i], method_getName(m), repl, (IMP *)&orig);
                if (orig) { gConfirmOrigs[key] = [NSValue valueWithPointer:orig]; installed++; ZUSLog(@"xác nhận gọi: đã lắp móc vào %@", key); }
            }
            free(ml);
        }
        free(classes);
        if (installed) gConfirmInstalled = YES;
        ZUSLog(@"xác nhận gọi: tổng %d móc", installed);
    } @catch (NSException *e) { ZUSLog(@"xác nhận gọi: lỗi lắp: %@", e.name); }
}

// ----- 1.3.5: móc THẲNG vào cửa gọi đi đã biết tên -----
// Bản cũ quét xổ số: trần 4 móc theo thứ tự class ngẫu nhiên — log máy
// thật 25/11 cho thấy nhiều phiên cả 4 suất bị class hệ thống không liên
// quan ăn hết (TUCallCenter, CXCallSourceManager, PLUSSchema...) và cổng
// xác nhận chưa từng kích hoạt nổi một lần. Nay móc thẳng vào đúng các
// cửa đã lộ diện trong log của chính Zalo, kiểm chữ ký trước khi móc;
// vòng quét cũ chỉ còn làm dự phòng khi cả 4 cửa thẳng đều vắng mặt.
static BOOL ZUSConfirmTryHook(NSString *clsName, NSString *selName, BOOL want4) {
    Class cls = NSClassFromString(clsName);
    if (!cls) { ZUSLog(@"xác nhận gọi: không thấy class %@ (bản Zalo khác?)", clsName); return NO; }
    SEL sel = NSSelectorFromString(selName);
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) { ZUSLog(@"xác nhận gọi: %@ không có hàm %@", clsName, selName); return NO; }
    NSString *key = [NSString stringWithFormat:@"%@|%@", clsName, selName];
    if (gConfirmOrigs[key]) return YES;
    NSString *e = [NSString stringWithUTF8String:method_getTypeEncoding(m) ?: ""];
    int argc = (int)method_getNumberOfArguments(m) - 2;
    BOOL ok = NO;
    if (want4 && argc == 4 && [e hasPrefix:@"v"]) {
        char *c0 = method_copyArgumentType(m, 2);
        char *c1 = method_copyArgumentType(m, 3);
        char *c2 = method_copyArgumentType(m, 4);
        char *c3 = method_copyArgumentType(m, 5);
        ok = c0 && c1 && c2 && c3 && c0[0] == '@' &&
             (c1[0] == 'q' || c1[0] == 'Q' || c1[0] == 'l' || c1[0] == 'L') &&
             (c2[0] == 'q' || c2[0] == 'Q' || c2[0] == 'l' || c2[0] == 'L') && c3[0] == '@';
        free(c0); free(c1); free(c2); free(c3);
    } else if (!want4 && argc == 1 && [e hasPrefix:@"v"] && [e containsString:@"@"]) {
        ok = YES;
    }
    if (!ok) { ZUSLog(@"xác nhận gọi: %@.%@ chữ ký lệch (enc=%@) — bỏ qua cho an toàn", clsName, selName, e); return NO; }
    void *orig = NULL;
    MSHookMessageEx(cls, sel, want4 ? (IMP)ZUSConfirmHook4 : (IMP)ZUSConfirmHook1, (IMP *)&orig);
    if (!orig) { ZUSLog(@"xác nhận gọi: lắp móc %@.%@ thất bại", clsName, selName); return NO; }
    gConfirmOrigs[key] = [NSValue valueWithPointer:orig];
    ZUSLog(@"xác nhận gọi: đã lắp móc THẲNG vào %@.%@", clsName, selName);
    return YES;
}

// 1.4.7: lắp cổng typed 3 tham số vào cửa gọi thật, kiểm chữ ký
// (@, số nguyên, số nguyên) + trả void ngay lúc lắp; không khớp
// thì không gắn cổng (lưới dò vẫn bao phủ hàm đó như thường).
static BOOL ZUSConfirmTryHook3(NSString *clsName, NSString *selName) {
    Class cls = objc_getClass(clsName.UTF8String);
    if (!cls) return NO;
    SEL sel = sel_registerName(selName.UTF8String);
    Method m = class_getInstanceMethod(cls, sel);
    if (!m) { ZUSLog(@"xác nhận gọi: không thấy %@.%@", clsName, selName); return NO; }
    NSString *e = [NSString stringWithUTF8String:method_getTypeEncoding(m) ?: ""];
    char at[3] = {0, 0, 0};
    for (int k = 0; k < 3; k++) {
        char *t = method_copyArgumentType(m, (unsigned)(k + 2));
        if (t) { at[k] = t[0]; free(t); }
    }
    BOOL ints = (at[1] == 'q' || at[1] == 'Q' || at[1] == 'i' || at[1] == 'I' || at[1] == 'l' || at[1] == 'L') &&
                (at[2] == 'q' || at[2] == 'Q' || at[2] == 'i' || at[2] == 'I' || at[2] == 'l' || at[2] == 'L');
    if (![e hasPrefix:@"v"] || method_getNumberOfArguments(m) != 5 || at[0] != '@' || !ints) {
        ZUSLog(@"xác nhận gọi: %@.%@ chữ ký không khớp dạng cổng 3 tham số (enc=%@) — không gắn cổng", clsName, selName, e);
        return NO;
    }
    NSString *key = [NSString stringWithFormat:@"%@|%@", clsName, selName];
    if (gConfirmOrigs[key]) return YES;
    void *orig = NULL;
    MSHookMessageEx(cls, sel, (IMP)ZUSConfirmHook3, (IMP *)&orig);
    if (!orig) return NO;
    gConfirmOrigs[key] = [NSValue valueWithPointer:orig];
    ZUSLog(@"xác nhận gọi: đã móc CỔNG vào cửa gọi thật %@.%@", clsName, selName);
    return YES;
}

// ----- 1.4.5: lưới cửa gọi thật -----
// Chẩn đoán từ log 4 ngày (11-24 → 11-27, ~90 phiên): 4 móc thẳng cũ
// lắp thành công mọi phiên nhưng số lần bắt được cuộc gọi = 0 — các
// hàm đó còn tồn tại trong bản Zalo 26.x nhưng nút gọi không còn đi
// qua chúng (đường cũ). Bản này trải một lưới lên MỌI hàm khả nghi là
// điểm bắt đầu cuộc gọi ĐI trong các lớp thuộc image Zalo có tên chứa
// "call": chữ ký khớp một trong các dạng cổng thì gắn CỔNG xác nhận
// (popup chạy ngay ở bản này), chữ ký lạ nhưng an toàn thì gắn DÒ —
// chỉ ghi log rồi cho qua nguyên vẹn, để nếu lưới cổng vẫn trượt thì
// log chỉ mặt cửa thật cho vòng sau. Mọi ứng viên đều qua cổng an
// toàn chữ ký ZUSEncodingIsSafeN + chỉ nhận hàm trả void; trần 48
// móc; hàm 0 tham số chỉ gắn dò (điểm bắt đầu gọi thật luôn mang
// theo đối tượng đích). Cập nhật 1.4.7: cửa gọi thật đã xác định
// là ZLCallManager.callWithUserId:withCallType:withSource: (cổng
// typed 3 tham số ở trên, lắp thẳng); dạng (q,q,B,block) của
// CallKitFlowManager.startCallId:... là CHẶNG SAU của đường gọi
// nên chỉ gắn dò; các hàm dựng giao diện (tên chứa add/layout/
// section) cũng chỉ gắn dò, không bao giờ gắn cổng.
static NSMutableDictionary *gCallProbeOrigs = nil;
static int gCallProbeLog = 0;

static long long ZUSCallProbeHook(__unsafe_unretained id self, SEL _cmd, void *a1, void *a2, void *a3, void *a4, void *a5, void *a6) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    if (gCallProbeLog < 60) {
        gCallProbeLog++;
        ZUSLog(@"dò gọi #%d: %@ (công tắc xác nhận %@) — hàm này CÓ chạy, chưa gắn cổng vì chữ ký lạ", gCallProbeLog, key, gConfirmCall ? @"BẬT" : @"tắt");
    }
    NSArray *rec = gCallProbeOrigs[key];
    if (!rec) return 0;
    void *orig = [rec[0] pointerValue];
    int argc = [rec[1] intValue];
    if (!orig) return 0;
    switch (argc) {
        case 0: return ((long long (*)(__unsafe_unretained id, SEL))orig)(self, _cmd);
        case 1: return ((long long (*)(__unsafe_unretained id, SEL, void *))orig)(self, _cmd, a1);
        case 2: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *))orig)(self, _cmd, a1, a2);
        case 3: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *))orig)(self, _cmd, a1, a2, a3);
        case 4: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4);
        case 5: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4, a5);
        default: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4, a5, a6);
    }
}

static BOOL gConfirmNetInstalled = NO;
static int ZUSInstallConfirmCallNet(void) {
    if (gConfirmNetInstalled) return 0;
    if (!gCallProbeOrigs) gCallProbeOrigs = [NSMutableDictionary dictionary];
    int gates = 0, probes = 0;
    @try {
        NSArray *patterns = @[@"startcall", @"makecall", @"callwith", @"callto", @"placecall", @"initiatecall", @"requestcall", @"calluser", @"voicecall", @"videocall", @"startvoice", @"startvideo", @"calltap", @"tapcall", @"callbutton", @"callaction"];
        NSArray *exclude = @[@"set", @"update", @"did", @"will", @"handle", @"receive", @"incoming", @"end", @"stop", @"finish", @"config", @"enable", @"state", @"answer", @"delete", @"fail", @"decline", @"reject", @"report", @"canmake", @"should", @"switch", @"exist"];
        unsigned cc = 0;
        Class *classes = objc_copyClassList(&cc);
        for (unsigned i = 0; i < cc; i++) {
            if (!ZUSClassIsZaloImage(classes[i])) continue;
            NSString *cn = NSStringFromClass(classes[i]);
            if (![[cn lowercaseString] containsString:@"call"]) continue;
            unsigned mc = 0;
            Method *ml = class_copyMethodList(classes[i], &mc);
            for (unsigned j = 0; j < mc; j++) {
                if (gates + probes >= 48) break;
                Method m = ml[j];
                NSString *sn = NSStringFromSelector(method_getName(m));
                NSString *sl = [sn lowercaseString];
                BOOL hit = NO;
                for (NSString *p in patterns) if ([sl containsString:p]) { hit = YES; break; }
                if (!hit) continue;
                BOOL bad = NO;
                for (NSString *x in exclude) if ([sl containsString:x]) { bad = YES; break; }
                if (bad) continue;
                NSString *key = [NSString stringWithFormat:@"%@|%@", cn, sn];
                if (gConfirmOrigs[key] || gCallProbeOrigs[key]) continue;
                NSString *e = [NSString stringWithUTF8String:method_getTypeEncoding(m) ?: ""];
                if (![e hasPrefix:@"v"]) continue;
                int argc = (int)method_getNumberOfArguments(m) - 2;
                if (argc < 0 || argc > 6) continue;
                if (!ZUSEncodingIsSafeN(m, argc)) continue;
                char at[6] = {0, 0, 0, 0, 0, 0};
                BOOL typesOk = YES;
                for (int k = 0; k < argc; k++) {
                    char *t = method_copyArgumentType(m, (unsigned)(k + 2));
                    if (!t) { typesOk = NO; break; }
                    at[k] = t[0];
                    free(t);
                }
                if (!typesOk) continue;
                IMP repl = NULL;
                BOOL isGate = NO;
                if (argc == 1 && at[0] == '@') { repl = (IMP)ZUSConfirmHook1; isGate = YES; }
                else if (argc == 3 && at[0] == '@' && (at[1] == 'q' || at[1] == 'Q' || at[1] == 'i' || at[1] == 'I' || at[1] == 'l' || at[1] == 'L') && (at[2] == 'q' || at[2] == 'Q' || at[2] == 'i' || at[2] == 'I' || at[2] == 'l' || at[2] == 'L')) { repl = (IMP)ZUSConfirmHook3; isGate = YES; }
                else if (argc == 4 && at[0] == '@' && (at[1] == 'q' || at[1] == 'Q') && (at[2] == 'q' || at[2] == 'Q') && at[3] == '@') { repl = (IMP)ZUSConfirmHook4; isGate = YES; }
                // 1.4.7: hàm dựng giao diện không bao giờ là cổng —
                // bản 1.4.5 đã gắn cổng oan vào _addMinimizeVideo
                // CallSection: của trang Cài đặt cuộc gọi.
                if (isGate && ([sl containsString:@"add"] || [sl containsString:@"layout"] || [sl containsString:@"section"])) isGate = NO;
                void *orig = NULL;
                if (isGate) {
                    MSHookMessageEx(classes[i], method_getName(m), repl, (IMP *)&orig);
                    if (orig) { gConfirmOrigs[key] = [NSValue valueWithPointer:orig]; gates++; ZUSLog(@"cổng gọi: đã gắn CỔNG vào %@ (lưới 1.4.7)", key); }
                } else {
                    MSHookMessageEx(classes[i], method_getName(m), (IMP)ZUSCallProbeHook, (IMP *)&orig);
                    if (orig) { gCallProbeOrigs[key] = @[[NSValue valueWithPointer:orig], @(argc)]; probes++; ZUSLog(@"cổng gọi: đã gắn DÒ vào %@ (lưới 1.4.7)", key); }
                }
            }
            free(ml);
            if (gates + probes >= 48) break;
        }
        free(classes);
    } @catch (NSException *e) { ZUSLog(@"cổng gọi: lỗi lắp lưới: %@", e.name); }
    gConfirmNetInstalled = YES;
    ZUSLog(@"cổng gọi: lưới xong — %d cổng, %d dò", gates, probes);
    return gates + probes;
}

static void ZUSInstallConfirmCall(void) {
    if (!gConfirmOrigs) gConfirmOrigs = [NSMutableDictionary dictionary];
    int n = 0;
    if (!gConfirmInstalled) {
        if (ZUSConfirmTryHook(@"ZLCallManager", @"callWithUserId:withCallType:withSource:withParams:", YES)) n++;
        if (ZUSConfirmTryHook3(@"ZLCallManager", @"callWithUserId:withCallType:withSource:")) n++;
        if (ZUSConfirmTryHook(@"ZACallOARouter", @"makeCallOAToUserId:callType:sourceCall:data:", YES)) n++;
        if (ZUSConfirmTryHook(@"ZLCallManager", @"switchToVideoCallWithCompletion:", NO)) n++;
        if (ZUSConfirmTryHook(@"GroupCallPresentationInterface", @"startCallWithSession:", NO)) n++;
        if (n) {
            gConfirmInstalled = YES;
            ZUSLog(@"xác nhận gọi: tổng %d móc thẳng", n);
        }
    }
    // 1.4.5: lưới cửa gọi thật — lắp kèm luôn, có cờ riêng chống lắp lại.
    int net = ZUSInstallConfirmCallNet();
    if (!gConfirmInstalled && !net) {
        ZUSLog(@"xác nhận gọi: không móc thẳng được cửa nào — chạy vòng quét dự phòng");
        ZUSInstallConfirmCallScan();
    }
}

// ----- 1.4.22: móc THẲNG tầng socket (thay hai lưới quét rộng) -----
// Hai lưới dò diện rộng của 1.4.20 (presence) và 1.4.21 (cửa gửi)
// quét MỌI lớp trong tiến trình ngay trên luồng giao diện: log máy
// thật 2026-12-02 đo được 4 lượt quét kết thúc ở giây 9/14/25/30
// sau khi mở Zalo — app đơ mấy chục giây, mở đoạn chat cũng phải
// xếp hàng sau việc quét (anh báo 12:02). Bản này GỠ SẠCH cả hai
// lưới (không còn quét, không còn 88 móc trampoline, kể cả móc lỡ
// dính vào logger:sendMessage:type: — đường ghi log nội bộ nóng
// nhất của Zalo). Bù lại, danh sách ứng viên của lưới gửi đã lộ
// các nghi phạm đích danh ở tầng socket nên gắn thẳng vài móc
// log-only vào đúng chúng — lắp ngay lập tức như 45 cửa thường,
// không quét gì cả:
//   UXSocket.sendElement: / sendAuthElement: — tin đi dạng
//     "element" qua socket (nghi phạm chính của cửa gửi);
//   UXAsyncSocket.resendChatElement: — đường gửi lại;
//   ZWebSocket.sendReq:completionBlock: — kênh request websocket;
//   HttpSendMsgManager.SendMsg: — đường HTTP dự phòng (lưới cũ
//     đã gắn mà không chạy lần nào dù anh có nhắn tin — giữ lại
//     để đối chứng). Móc vẫn chỉ ghi log, cho qua nguyên vẹn.
static NSMutableDictionary *gSocketOrigs = nil;
static NSMutableDictionary *gSocketFires = nil;
static int gSocketLogLines = 0;

static NSString *ZUSSocketArgDesc(void *a, char t) {
    if (t == '@') {
        if (!a) return @"(nil)";
        id o = (__bridge id)a;
        if ([o isKindOfClass:[NSString class]] && [(NSString *)o length] <= 80) return [NSString stringWithFormat:@"'%@'", o];
        if ([o isKindOfClass:[NSNumber class]]) return [(NSNumber *)o stringValue];
        return NSStringFromClass(object_getClass(o)) ?: @"?";
    }
    return [NSString stringWithFormat:@"%lld", (long long)(intptr_t)a];
}

static NSArray *ZUSSocketRecFor(__unsafe_unretained id self, SEL _cmd, NSString **outKey) {
    NSString *sn = NSStringFromSelector(_cmd);
    Class c = object_getClass(self);
    for (int depth = 0; c && depth < 12; depth++) {
        NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(c), sn];
        NSArray *rec = gSocketOrigs[key];
        if (rec) { if (outKey) *outKey = key; return rec; }
        c = class_getSuperclass(c);
    }
    return nil;
}

static long long ZUSSocketProbeHook(__unsafe_unretained id self, SEL _cmd, void *a1, void *a2, void *a3, void *a4, void *a5, void *a6) {
    NSString *key = nil;
    NSArray *rec = ZUSSocketRecFor(self, _cmd, &key);
    if (!rec) return 0;
    int fired = [gSocketFires[key] intValue];
    if (fired < 6 && gSocketLogLines < 150) {
        gSocketFires[key] = @(fired + 1);
        gSocketLogLines++;
        NSString *types = rec[2];
        void *args[6] = {a1, a2, a3, a4, a5, a6};
        NSMutableArray *ds = [NSMutableArray array];
        for (NSUInteger k = 0; k < types.length && k < 6; k++) {
            [ds addObject:ZUSSocketArgDesc(args[k], (char)[types characterAtIndex:k])];
        }
        ZUSLog(@"dò socket: CHẠY %@ (%@)", key, [ds componentsJoinedByString:@", "]);
    }
    void *orig = [rec[0] pointerValue];
    int argc = [rec[1] intValue];
    if (!orig) return 0;
    switch (argc) {
        case 0: return ((long long (*)(__unsafe_unretained id, SEL))orig)(self, _cmd);
        case 1: return ((long long (*)(__unsafe_unretained id, SEL, void *))orig)(self, _cmd, a1);
        case 2: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *))orig)(self, _cmd, a1, a2);
        case 3: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *))orig)(self, _cmd, a1, a2, a3);
        case 4: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4);
        case 5: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4, a5);
        default: return ((long long (*)(__unsafe_unretained id, SEL, void *, void *, void *, void *, void *, void *))orig)(self, _cmd, a1, a2, a3, a4, a5, a6);
    }
}

static void ZUSSocketTryHook(NSString *clsName, NSString *selName) {
    NSMutableArray *found = [NSMutableArray array];
    ZUSCollectClassesNamed(clsName, found);
    if (!found.count) { ZUSLog(@"dò socket: không thấy lớp %@", clsName); return; }
    SEL sel = NSSelectorFromString(selName);
    for (id clsObj in found) {
        Class cls = (Class)clsObj;
        Method m = class_getInstanceMethod(cls, sel);
        if (!m) { ZUSLog(@"dò socket: %@ không có hàm %@", clsName, selName); continue; }
        NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(cls), selName];
        if (gSocketOrigs[key]) continue;
        int argc = (int)method_getNumberOfArguments(m) - 2;
        if (argc < 0 || argc > 6 || !ZUSEncodingIsSafeN(m, argc)) {
            ZUSLog(@"dò socket: %@ chữ ký không an toàn — bỏ qua", key);
            continue;
        }
        NSMutableString *typeChars = [NSMutableString string];
        BOOL typesOk = YES;
        for (int k = 0; k < argc; k++) {
            char *t = method_copyArgumentType(m, (unsigned)(k + 2));
            if (!t) { typesOk = NO; break; }
            [typeChars appendFormat:@"%c", t[0]];
            free(t);
        }
        if (!typesOk) continue;
        void *orig = NULL;
        MSHookMessageEx(cls, sel, (IMP)ZUSSocketProbeHook, (IMP *)&orig);
        if (orig) {
            gSocketOrigs[key] = @[[NSValue valueWithPointer:orig], @(argc), [typeChars copy]];
            ZUSLog(@"dò socket: đã gắn vào %@", key);
        }
    }
}

static void ZUSInstallSocketProbe(void) {
    if (!gSocketOrigs) gSocketOrigs = [NSMutableDictionary dictionary];
    if (!gSocketFires) gSocketFires = [NSMutableDictionary dictionary];
    ZUSSocketTryHook(@"UXSocket", @"sendElement:");
    ZUSSocketTryHook(@"UXSocket", @"sendAuthElement:");
    ZUSSocketTryHook(@"UXAsyncSocket", @"resendChatElement:");
    ZUSSocketTryHook(@"ZWebSocket", @"sendReq:completionBlock:");
    ZUSSocketTryHook(@"HttpSendMsgManager", @"SendMsg:");
}

// ================= 1.4.26: chống thu hồi VIẾT-LẠI (thử nghiệm) =================
// Port cơ chế từ ZolaRK (FadedRK) vào lõi ZUS. Thay vì chỉ
// CHẶN lệnh thu hồi như 45 cửa hiện có, lớp này VIẾT LẠI nội
// dung entity ngay tại bộ xử lý thu hồi của Zalo: tin chữ giữ
// nguyên nội dung gốc + thẻ "[Tin nhắn đã bị thu hồi]" ngay
// trong bong bóng; tin media được ghi mã vào sổ để cell gắn
// huy hiệu đỏ "Đã thu hồi" và file đính kèm không bị xoá.
// Mặc định TẮT (công tắc riêng ở bảng ZUS); mọi móc thoát
// ngay về orig khi công tắc tắt hoặc chống thu hồi tổng tắt.
// Cửa ChatUIManager.handleUpdateUndo... KHÔNG đụng vào —
// cửa đó cơ chế chặn hiện có của ZUS đã giữ, tránh xung đột
// hai cơ chế trên cùng một cửa (đúng thoả thuận gộp).
// An toàn theo bài học #54: các móc ở đây là móc RIÊNG có
// chữ ký cố định, và lúc lắp đặt mọi cửa đều được kiểm tra
// số tham số + kiểu từng tham số + kiểu trả về; sai lệch là
// bỏ qua cửa đó, không móc liều.
static BOOL ZUSRewriteGate(void) {
    return gEnabled && gAntiRecall && gRewriteRecall;
}

static NSString *ZUSRewriteMessageId(id obj) {
    if (!obj) return nil;
    id value = nil;
    SEL sel = NSSelectorFromString(@"messageId");
    if ([obj respondsToSelector:sel]) {
        @try { value = ((id (*)(id, SEL))objc_msgSend)(obj, sel); } @catch (NSException *e) {}
    }
    if (!value) {
        @try { value = [obj valueForKey:@"messageId"]; } @catch (NSException *e) {}
    }
    // 1.4.33 FIX-F: trên Zalo 26.11 giá trị messageId là
    // OBJECT BỌC lớp MessageId — không phải NSString/
    // NSNumber — nên hai dòng nhận dạng cũ luôn trượt, mã
    // ra nil cho mọi entity thật và cả lớp viết-lại nằm
    // im từ 1.4.26 (log 1.4.32: cửa chạy 14 lần mà 0 lần
    // ghi được mã media, 0 lần giữ được bong bóng). Đưa
    // giá trị qua bộ bóc vỏ của kho (ZUSVaultUnwrapID,
    // đã chứng minh ở 1.4.28); vẫn trống thì lấy cả bộ
    // mã của entity qua ZUSVaultEntityID (messageId /
    // globalId / clientId / msgId / messageID, đều bóc
    // vỏ). Mọi móc viết-lại đều chảy qua hàm này nên sửa
    // một chỗ là thông cả bốn cửa.
    NSString *unwrapped = ZUSVaultUnwrapID(value);
    if (unwrapped.length) return unwrapped;
    return ZUSVaultEntityID(obj);
}

static BOOL ZUSRewriteBoolIvar(id obj, const char *name) {
    if (!obj || !name) return NO;
    Ivar ivar = class_getInstanceVariable(object_getClass(obj), name);
    if (!ivar) return NO;
    const char *enc = ivar_getTypeEncoding(ivar);
    if (!enc || (enc[0] != 'B' && enc[0] != 'c' && enc[0] != 'C')) return NO;
    return *(BOOL *)((char *)(__bridge void *)obj + ivar_getOffset(ivar));
}

// 1.4.33 FIX-F: cờ tự thu hồi — bản dò 1.4.27 liệt kê
// CẢ hai cách viết của ivar trong chuỗi lớp của
// ChatEntity: "_isRecallDelByMySelf" và "__isRecallDel-
// ByMySelf" (hai gạch dưới đầu). Tên nào có ivar thật
// thì đọc tên đó.
static BOOL ZUSRewriteOwnRecall(id obj) {
    if (!obj) return NO;
    if (class_getInstanceVariable(object_getClass(obj), "_isRecallDelByMySelf"))
        return ZUSRewriteBoolIvar(obj, "_isRecallDelByMySelf");
    return ZUSRewriteBoolIvar(obj, "__isRecallDelByMySelf");
}

static NSInteger ZUSRewriteIntValue(id obj, NSString *key) {
    if (!obj || !key) return 0;
    id v = nil;
    @try { v = [obj valueForKey:key]; } @catch (NSException *e) {}
    if ([v isKindOfClass:[NSNumber class]]) return [v integerValue];
    if ([v isKindOfClass:[NSString class]]) return [v integerValue];
    return 0;
}

static BOOL ZUSRewriteBoolSelector(id obj, NSString *name) {
    if (!obj) return NO;
    SEL sel = NSSelectorFromString(name);
    if (![obj respondsToSelector:sel]) return NO;
    @try { return ((BOOL (*)(id, SEL))objc_msgSend)(obj, sel); } @catch (NSException *e) { return NO; }
}

static BOOL ZUSRewriteIsMediaEntity(id entity) {
    if (!entity) return NO;
    if (ZUSRewriteIntValue(entity, @"mediatype") != 0) return YES;
    for (NSString *name in @[@"isPhotoType", @"isVideoType", @"isVoiceType", @"isFileType",
                             @"isStickerMessage", @"isGifType", @"isLocationType", @"isContactType",
                             @"isLinkType", @"isVideoCallType", @"isVoiceCallType", @"isBankTransferType"]) {
        if (ZUSRewriteBoolSelector(entity, name)) return YES;
    }
    return NO;
}

static BOOL ZUSRewriteIsPlaceholder(NSString *text) {
    if (!text.length) return YES;
    if ([text containsString:@"đã được thu hồi"] || [text containsString:@"đã bị thu hồi"]) return YES;
    if ([text containsString:@"has been recalled"]) return YES;
    return NO;
}

static NSString *ZUSRewriteEntityText(id entity) {
    if (!entity) return nil;
    id v = nil;
    @try { v = [entity valueForKey:@"message"]; } @catch (NSException *e) {}
    return [v isKindOfClass:[NSString class]] ? v : nil;
}

// ----- sổ ghi mã media đã thu hồi (cho huy hiệu + giữ file) -----
static NSMutableSet *gRewriteMediaIds = nil;

static NSString *ZUSRewriteStoreFolder(void) {
    NSString *base = [NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES) firstObject];
    NSString *folder = [base stringByAppendingPathComponent:@"ZUS"];
    [[NSFileManager defaultManager] createDirectoryAtPath:folder withIntermediateDirectories:YES attributes:nil error:nil];
    return folder;
}

static void ZUSRewriteLoadMediaIds(void) {
    // 1.4.47: nạp một lần bằng dispatch_once —
    // bản cũ "chưa có thì tạo" không khoá: hai
    // luồng xử lý tin cùng tới lần đầu có thể
    // tạo HAI tập khác nhau rồi mỗi luồng khoá
    // @synchronized trên một tập khác nhau.
    // Nạp đúng một lần, danh tính tập ổn định,
    // các lần ghi/đọc sau vẫn khoá như cũ.
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        gRewriteMediaIds = [NSMutableSet set];
        @try {
            NSArray *arr = [NSArray arrayWithContentsOfFile:[ZUSRewriteStoreFolder() stringByAppendingPathComponent:@"RecalledMediaIds.plist"]];
            for (id v in arr) if ([v isKindOfClass:[NSString class]]) [gRewriteMediaIds addObject:v];
        } @catch (NSException *e) {}
    });
}

static void ZUSRewriteRecordMediaId(NSString *mid) {
    if (!mid.length) return;
    ZUSRewriteLoadMediaIds();
    @synchronized (gRewriteMediaIds) {
        if ([gRewriteMediaIds containsObject:mid]) return;
        [gRewriteMediaIds addObject:mid];
        // Chỉ ghi đĩa khi có mã MỚI (sự kiện hiếm) — không ghi
        // theo nhịp hiển thị, giữ máy mượt.
        @try { [[gRewriteMediaIds allObjects] writeToFile:[ZUSRewriteStoreFolder() stringByAppendingPathComponent:@"RecalledMediaIds.plist"] atomically:YES]; } @catch (NSException *e) {}
    }
}

static BOOL ZUSRewriteIsRecordedMedia(id obj) {
    NSString *mid = ZUSRewriteMessageId(obj);
    if (!mid.length) return NO;
    ZUSRewriteLoadMediaIds();
    @synchronized (gRewriteMediaIds) {
        return [gRewriteMediaIds containsObject:mid];
    }
}

// ----- sổ ghi mã tin CHỮ đã thu hồi (cho huy hiệu đỏ) -----
// 1.4.54: bản song song của sổ media ở trên — cùng
// khuôn (nạp một lần bằng dispatch_once theo bài
// 1.4.47, khoá @synchronized trên chính tập, chỉ
// ghi đĩa khi có mã MỚI, không trần/khử — y hệt
// kỷ luật của sổ media), khác đúng hai chỗ: tập
// riêng + file riêng RecalledTextIds.plist. Tin
// chữ khôi phục thành công ở cửa thu hồi được ghi
// mã vào đây; móc hiển thị tra sổ này để gắn huy
// hiệu đỏ cho bong bóng tin chữ như với media.
// 1.4.55: CHẶN MÃ RÁC + DỌN SỔ — log máy
// thật 1.4.54 (ZUS12) chốt mã ghi sổ là
// đúng chuỗi "0": khâu bóc mã ở cửa thu
// hồi cho tin của chính mình sập về 0
// (object bọc MessageId / khoá dự phòng
// cho 0, các nhánh NSNumber của bộ bóc
// vỏ không có chốt chống 0), mã "0" lọt
// vào sổ bền, và lúc hiển thị rất nhiều
// entity cũng bóc ra "0" nên tra sổ
// khớp khắp nơi — huy hiệu đỏ dính lên
// mọi tin. Mã rác này có từ trước
// 1.4.54 nhưng vô hại (chỉ làm khoá lưu
// chữ); 1.4.54 là bản đầu lấy nó ra
// quyết định gắn huy hiệu. Bản này thêm
// chốt hợp lệ (chuỗi số, dài ≥ 6 ký tự,
// không toàn số 0) ngay trong ba hàm
// của sổ này: ghi — rác thì bỏ; tra —
// rác thì trả KHÔNG; nạp — quét bỏ mã
// rác đã lưu, ghi lại file sạch + log
// một lần. Chuỗi trích mã dùng chung
// (bóc vỏ / entity / mã viết-lại) và
// mọi nơi dùng khác giữ nguyên từng
// dòng — chốt CHỈ nằm trong sổ này.
static NSMutableSet *gRewriteTextIds = nil;

// 1.4.55: mã hợp lệ cho sổ huy hiệu tin
// chữ — mã thật của Zalo là chuỗi số
// dài (13 chữ số); "0", "", "000000",
// mã ngắn hay lẫn ký tự lạ đều là rác.
static BOOL ZUSRewriteTextIdValid(NSString *mid) {
    if (![mid isKindOfClass:[NSString class]]) return NO;
    NSUInteger n = mid.length;
    if (n < 6) return NO;
    BOOL anyNonZero = NO;
    for (NSUInteger i = 0; i < n; i++) {
        unichar c = [mid characterAtIndex:i];
        if (c < '0' || c > '9') return NO;
        if (c != '0') anyNonZero = YES;
    }
    return anyNonZero;
}

static void ZUSRewriteLoadTextIds(void) {
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        gRewriteTextIds = [NSMutableSet set];
        @try {
            NSArray *arr = [NSArray arrayWithContentsOfFile:[ZUSRewriteStoreFolder() stringByAppendingPathComponent:@"RecalledTextIds.plist"]];
            for (id v in arr) if ([v isKindOfClass:[NSString class]]) [gRewriteTextIds addObject:v];
            // 1.4.55: dọn mã rác đã lỡ lưu (điển
            // hình "0" của 1.4.54) ngay trong lần
            // nạp này; có dọn thì ghi lại file
            // sạch + log một lần.
            NSMutableArray *junk = [NSMutableArray array];
            for (NSString *v in gRewriteTextIds) if (!ZUSRewriteTextIdValid(v)) [junk addObject:v];
            if (junk.count) {
                for (NSString *v in junk) [gRewriteTextIds removeObject:v];
                [[gRewriteTextIds allObjects] writeToFile:[ZUSRewriteStoreFolder() stringByAppendingPathComponent:@"RecalledTextIds.plist"] atomically:YES];
                ZUSLog(@"viết-lại: sổ huy hiệu tin chữ đã dọn %lu mã rác", (unsigned long)junk.count);
            }
        } @catch (NSException *e) {}
    });
}

static void ZUSRewriteRecordTextId(NSString *mid) {
    if (!ZUSRewriteTextIdValid(mid)) return; // 1.4.55: mã rác ("0"…) thì không ghi sổ
    ZUSRewriteLoadTextIds();
    @synchronized (gRewriteTextIds) {
        if ([gRewriteTextIds containsObject:mid]) return;
        [gRewriteTextIds addObject:mid];
        // Chỉ ghi đĩa khi có mã MỚI (sự kiện hiếm) — như sổ media.
        @try { [[gRewriteTextIds allObjects] writeToFile:[ZUSRewriteStoreFolder() stringByAppendingPathComponent:@"RecalledTextIds.plist"] atomically:YES]; } @catch (NSException *e) {}
    }
}

static BOOL ZUSRewriteIsRecordedText(id obj) {
    NSString *mid = ZUSRewriteMessageId(obj);
    if (!ZUSRewriteTextIdValid(mid)) return NO; // 1.4.55: mã rác thì coi như không có trong sổ
    ZUSRewriteLoadTextIds();
    @synchronized (gRewriteTextIds) {
        return [gRewriteTextIds containsObject:mid];
    }
}

// ----- kho giữ nội dung gốc của tin chữ (theo mã tin) -----
static NSString *ZUSRewriteStoredOriginal(NSString *mid) {
    if (!mid.length) return nil;
    return [[NSUserDefaults standardUserDefaults] stringForKey:[@"ZUS.rewrite.original." stringByAppendingString:mid]];
}

static void ZUSRewriteStoreOriginal(NSString *mid, NSString *text) {
    if (!mid.length || !text.length) return;
    [[NSUserDefaults standardUserDefaults] setObject:text forKey:[@"ZUS.rewrite.original." stringByAppendingString:mid]];
}

// ----- huy hiệu đỏ "Đã thu hồi" trên cell media -----
static void ZUSRewriteApplyBadge(id cell) {
    if (![cell isKindOfClass:[UIView class]]) return;
    UIView *host = nil;
    @try { id v = [cell valueForKey:@"_menuButton"]; if ([v isKindOfClass:[UIView class]]) host = v; } @catch (NSException *e) {}
    if (!host && [cell isKindOfClass:[UITableViewCell class]]) host = [(UITableViewCell *)cell contentView];
    if (!host) return;
    NSInteger tag = 0x5A555242; // "ZUBR"
    UILabel *badge = (UILabel *)[host viewWithTag:tag];
    if (!badge) {
        badge = [[UILabel alloc] init];
        badge.tag = tag;
        badge.text = @"Đã thu hồi";
        badge.font = [UIFont systemFontOfSize:9 weight:UIFontWeightSemibold];
        badge.textColor = [UIColor whiteColor];
        badge.textAlignment = NSTextAlignmentCenter;
        badge.backgroundColor = [UIColor colorWithRed:1.0 green:0.23 blue:0.19 alpha:0.95];
        badge.layer.cornerRadius = 6;
        badge.layer.masksToBounds = YES;
        badge.translatesAutoresizingMaskIntoConstraints = NO;
        [host addSubview:badge];
        [NSLayoutConstraint activateConstraints:@[
            [badge.topAnchor constraintEqualToAnchor:host.topAnchor constant:2],
            [badge.trailingAnchor constraintEqualToAnchor:host.trailingAnchor constant:-2],
            [badge.widthAnchor constraintGreaterThanOrEqualToConstant:52],
            [badge.heightAnchor constraintEqualToConstant:12],
        ]];
    }
    badge.hidden = NO;
    [host bringSubviewToFront:badge];
}

static void ZUSRewriteBadgeForItem(id item) {
    id cell = nil;
    @try { cell = [item valueForKey:@"cell"]; } @catch (NSException *e) {}
    if (cell) ZUSRewriteApplyBadge(cell);
}

// ----- các móc viết-lại -----
static void (*gRewriteOrigUpdateUndo)(id, SEL, id) = NULL;
static NSMutableSet *gRewriteProcessedIds = nil; // 1.4.35: mã tin đã viết-lại trong phiên — chặn xử lý lặp làm bong bóng nhảy
// 1.4.47: khoá riêng cho sổ mã đã xử lý của
// lớp viết-lại — cửa viết-lại chạy trên các
// luồng xử lý tin của Zalo, bản cũ tra/thêm
// vào tập NSMutableSet này không hề có khoá
// (cùng họ rủi ro với kho thu hồi ở .ips
// 17:54:20). Mọi lần chạm vào tập đều qua
// @synchronized trên khoá này (không khoá
// trên chính tập vì lúc tạo tập còn là nil).
static NSObject *ZUSRewriteProcessedLock(void) {
    static NSObject *lock = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ lock = [[NSObject alloc] init]; });
    return lock;
}
static void ZUSRewriteUpdateUndo(id rcv, SEL _cmd, id entity) {
    // 1.4.28: ghi 8 lần chạy đầu BẤT KỂ công tắc — bản
    // 1.4.27 im lặng khi công tắc tắt nên log không phân
    // biệt được "cửa không chạy" với "chạy mà công tắc tắt"
    // (điểm mù ở log 2026-12-03 18:14). Chỉ ghi, không đổi
    // hành vi: cổng ở dưới vẫn quyết định như cũ.
    {
        static int zusRewriteFireLog = 0;
        if (zusRewriteFireLog < 8) {
            zusRewriteFireLog++;
            ZUSLog(@"viết-lại: cửa updateUndoMessageContent: ĐÃ CHẠY lần %d — cổng=%d (chính=%d, chống thu hồi=%d, viết-lại=%d), media=%d, tự thu hồi=%d",
                   zusRewriteFireLog, (int)ZUSRewriteGate(), (int)gEnabled, (int)gAntiRecall, (int)gRewriteRecall,
                   entity ? (int)ZUSRewriteIsMediaEntity(entity) : -1,
                   entity ? (int)ZUSRewriteOwnRecall(entity) : -1);
        }
    }
    if (!ZUSRewriteGate()) {
        if (gRewriteOrigUpdateUndo) gRewriteOrigUpdateUndo(rcv, _cmd, entity);
        return;
    }
    @try {
        if (!entity) {
            if (gRewriteOrigUpdateUndo) gRewriteOrigUpdateUndo(rcv, _cmd, entity);
            return;
        }
        // 1.4.59 (a): ĐĂNG KÝ PHÁN QUYẾT CHUYỂN
        // TAY cho cửa ghi DB — đăng ký cho MỌI
        // lần cửa này chạy (tin chữ lẫn media),
        // phân loại bằng ĐÚNG bộ phân loại của
        // cửa này trên entity ở trạng thái
        // TRƯỚC thu hồi. Nhánh tin chữ ở dưới
        // bổ sung nội dung gốc vào đúng mục
        // này; nhánh media chỉ cần phán quyết
        // media để cửa ghi DB giữ chặn mà
        // không phải tự phân loại lại trên
        // entity đã bị thu hồi biến đổi (điểm
        // chết của 1.4.58 trong log ZUS16).
        ZUSRewritePendingSet(entity, ZUSRewriteIsMediaEntity(entity), nil);
        // 1.4.53: tin do CHÍNH mình thu hồi — MEDIA vẫn
        // để Zalo xử lý như gốc (ngoài phạm vi vòng này);
        // tin CHỮ thì chảy tiếp xuống nhánh tin chữ ở
        // dưới. 1.4.56 (a): nhánh tin chữ nay là CƠ CHẾ
        // B — tự thu hồi cũng như tin đến: cất bản sao
        // rồi GỌI GỐC cho Zalo thu hồi thật (xem khối
        // 1.4.56 ngay dưới nhánh media).
        BOOL zusRWSelfRecall = ZUSRewriteOwnRecall(entity);
        if (zusRWSelfRecall && ZUSRewriteIsMediaEntity(entity)) {
            if (gRewriteOrigUpdateUndo) gRewriteOrigUpdateUndo(rcv, _cmd, entity);
            return;
        }
        NSString *mid = ZUSRewriteMessageId(entity);
        // 1.4.35: tin đã xử lý trong phiên này thì bỏ qua
        // hẳn — không ghi lại chữ, không ép tính lại kích
        // thước, và KHÔNG gọi gốc (gọi gốc sẽ lật bong
        // bóng về dòng thu hồi). Lần xử lý đầu đã viết-lại
        // xong; các đợt đồng bộ sau của Zalo cứ bắn lại
        // cùng một lệnh thu hồi là bong bóng nhảy một lần
        // (anh báo "nhảy tùm lum", log 1.4.34 cho thấy một
        // mã bị viết-lại 3 lần trong một phiên).
        // 1.4.47: tạo tập + tra trùng trong cùng
        // một khoá (bản cũ không khoá).
        BOOL zusRWProcessed = NO;
        @synchronized (ZUSRewriteProcessedLock()) {
            if (!gRewriteProcessedIds) gRewriteProcessedIds = [NSMutableSet set];
            if (mid.length && [gRewriteProcessedIds containsObject:mid]) zusRWProcessed = YES;
        }
        if (zusRWProcessed) {
            static int pglog = 0;
            if (pglog++ < 6) ZUSLog(@"viết-lại: tin %@ đã xử lý trong phiên này — bỏ qua để bong bóng khỏi nhảy", mid);
            return;
        }
        if (ZUSRewriteIsMediaEntity(entity)) {
            // Media: không sửa entity — chỉ ghi mã vào sổ để
            // cell gắn huy hiệu và file không bị xoá.
            if (mid.length) {
                ZUSRewriteRecordMediaId(mid);
                @synchronized (ZUSRewriteProcessedLock()) { [gRewriteProcessedIds addObject:mid]; } // 1.4.47: ghi sổ trong khoá
                static int mlog = 0;
                if (mlog++ < 10) ZUSLog(@"viết-lại: đã ghi mã media bị thu hồi %@", mid);
            }
            if (!mid.length) {
                static int mlogMiss = 0;
                if (mlogMiss++ < 10) ZUSLog(@"viết-lại: media bị thu hồi nhưng KHÔNG bóc được mã — đã nuốt ở cửa này, sổ không có mã");
            }
            return;
        }
        // 1.4.56 (a) CƠ CHẾ B — TIN CHỮ: CẤT BẢN SAO
        // RỒI NHẢ CHO ZALO THU HỒI THẬT. Khối này thay
        // hẳn luồng cơ chế A của các bản ≤1.4.55 (nuốt
        // lệnh thu hồi + vá chữ vào entity + xoá cache
        // mention/RTF + ép tính lại kích thước + ghi
        // sổ chống-lặp), theo đúng định nghĩa anh chốt
        // 2026-12-07 00:38: thu hồi phải là THẬT trong
        // dữ liệu của Zalo (tắt tweak là thấy dòng thu
        // hồi mặc định của Zalo); khi tweak bật, bản
        // sao đã cất được HIỆN Ở TẦNG VIEW thay dòng
        // thu hồi, kèm huy hiệu đỏ (xem móc hiển thị).
        // Cách làm ở cửa này: bóc nội dung gốc theo
        // ĐÚNG thứ tự nguồn cũ (originTextRecallMsg →
        // kho riêng → chữ hiện tại của entity); bóc
        // được nội dung thật VÀ mã hợp lệ (chốt
        // 1.4.55) thì cất bản sao vào kho riêng + ghi
        // mã vào sổ huy hiệu tin chữ — XONG LÀ GỌI
        // GỐC, luôn luôn, cho mọi tin chữ (kể cả tự
        // thu hồi): không vá chữ, không xoá cache,
        // không ép kích thước, không ghi sổ chống-lặp
        // (cửa chạy lại thì cất lại cùng một nội dung
        // gốc — vô hại). Cửa này chỉ có entity, KHÔNG
        // có tay nắm item nên mã rác (kiểu "0" của
        // tin tự thu hồi) không có đường lấy mã phía
        // item ở đây: bỏ cất/ghi-sổ cho các tin đó và
        // ghi rõ "không mã" trong log (phía hiển thị
        // tra mã phía item sau — nhưng không có bản
        // sao thì cũng không hiện được, đúng giới
        // hạn đã nói trước).
        // 1.4.59 (a): GIỮ TIN NGAY TẠI CỬA —
        // bổ sung vào luồng 1.4.56 ở trên: sau
        // khi GỌI GỐC (thu hồi áp thật vào
        // entity trong bộ nhớ), ghi NGAY nội
        // dung gốc vừa chụp được trở lại vào
        // entity, đúng khuôn ghi có điều kiện
        // 1.4.35/1.4.55 của nhánh khôi phục
        // trước 1.4.56 (chỉ ghi khi chữ thật
        // sự đổi, xoá mentionString/rtfString,
        // set needUpdateSize khi đổi). Lý do
        // dời khâu giữ về tận cửa: ở đây nội
        // dung gốc nằm ngay trong entity —
        // không cần mã (hết điểm mù mã rác
        // của tin tự thu hồi), không tra kho,
        // không chờ lượt hiển thị (khâu hiển
        // thị cơ chế C của 1.4.58 chạy 0 lần
        // trên trạng thái sống sau thu hồi —
        // log ZUS16). Dữ liệu bền của Zalo
        // vẫn ghi thu hồi THẬT nhờ các cửa
        // đã nhả (parser tin chữ 1.4.56 + cửa
        // ghi DB theo phán quyết chuyển
        // tay); phần ghi ở đây chỉ nằm trong
        // bộ nhớ. Không chụp được nội dung
        // gốc thì bỏ qua khâu ghi — không
        // bao giờ ghi rỗng hay ghi dòng thu
        // hồi thay nội dung.
        NSString *original = nil;
        @try { id v = [entity valueForKey:@"originTextRecallMsg"]; if ([v isKindOfClass:[NSString class]]) original = v; } @catch (NSException *e) {}
        if (ZUSRewriteIsPlaceholder(original)) original = ZUSRewriteStoredOriginal(mid);
        if (ZUSRewriteIsPlaceholder(original)) {
            NSString *cur = ZUSRewriteEntityText(entity);
            if (!ZUSRewriteIsPlaceholder(cur)) original = cur;
        }
        // 1.4.59 (a): nội dung gốc DÙNG ĐƯỢC —
        // có chữ và không phải dòng thu hồi.
        // Bổ sung vào mục phán quyết đã đăng
        // ký ở đầu cửa: cửa ghi DB dùng nó để
        // cất kho riêng + ghi sổ huy hiệu
        // theo mã thu hồi thật của nó.
        NSString *zusRWOriginal = (original.length && !ZUSRewriteIsPlaceholder(original)) ? original : nil;
        if (zusRWOriginal) ZUSRewritePendingSet(entity, NO, zusRWOriginal);
        BOOL zusRWBStashed = NO;
        if (!ZUSRewriteIsPlaceholder(original) && ZUSRewriteTextIdValid(mid)) {
            ZUSRewriteStoreOriginal(mid, original);
            ZUSRewriteRecordTextId(mid);
            zusRWBStashed = YES;
        }
        {
            static int blog = 0;
            if (blog++ < 10) ZUSLog(@"viết-lại B: đã cất bản sao + nhả cho Zalo thu hồi thật (id=%@)", zusRWBStashed ? mid : @"không mã");
        }
        if (gRewriteOrigUpdateUndo) gRewriteOrigUpdateUndo(rcv, _cmd, entity);
        // 1.4.59 (a): GỌI GỐC XONG — GHI LẠI
        // NGAY TẠI CỬA: entity vừa bị thu hồi
        // áp vào (chữ đã thành dòng thu hồi);
        // ghi nội dung gốc đã chụp trở lại
        // đúng khuôn 1.4.35/1.4.55 như khâu
        // hiển thị cơ chế C vẫn làm — chỉ ghi
        // trường message khi chữ thật sự đổi,
        // xoá cache mention/RTF, set
        // needUpdateSize khi đổi để ô tự vẽ
        // lại và đo lại bong bóng. Lượt hiển
        // thị sau thấy entity đã mang đúng
        // bản gốc thì không ghi lại nữa (điều
        // kiện đổi tự chặn — bong bóng không
        // nhảy, cùng kỷ luật chống-lặp của
        // 1.4.35). Không có nội dung gốc thì
        // không ghi gì cả.
        if (zusRWOriginal) {
            NSString *zusRWCur = ZUSRewriteEntityText(entity);
            BOOL zusRWChanged = ![zusRWCur isEqualToString:zusRWOriginal];
            if (zusRWChanged) { @try { [entity setValue:zusRWOriginal forKey:@"message"]; } @catch (NSException *e) {} }
            @try { [entity setValue:nil forKey:@"mentionString"]; } @catch (NSException *e) {}
            @try { [entity setValue:nil forKey:@"rtfString"]; } @catch (NSException *e) {}
            if (zusRWChanged) { @try { [entity setValue:@YES forKey:@"needUpdateSize"]; } @catch (NSException *e) {} }
            if (zusRWChanged) {
                static BOOL zusRWDoorLogged = NO;
                if (!zusRWDoorLogged) {
                    zusRWDoorLogged = YES;
                    ZUSLog(@"viết-lại C: đã giữ tin ngay tại cửa thu hồi (id=%@)", ZUSRewriteTextIdValid(mid) ? mid : @"không mã");
                }
            }
        }
        return;
    } @catch (NSException *e) {
        if (gRewriteOrigUpdateUndo) gRewriteOrigUpdateUndo(rcv, _cmd, entity);
    }
}

static BOOL (*gRewriteOrigDeleteFile)(id, SEL, id) = NULL;
static BOOL ZUSRewriteDeleteFile(id rcv, SEL _cmd, id arg) {
    if (ZUSRewriteGate() && ZUSRewriteIsRecordedMedia(arg)) return NO;
    return gRewriteOrigDeleteFile ? gRewriteOrigDeleteFile(rcv, _cmd, arg) : YES;
}

static void (*gRewriteOrigProviderUndo)(id, SEL, id, id, id) = NULL;
static BOOL ZUSRewriteItemIsUndoOrDelete(id item);
static NSString *ZUSRewriteVaultOriginal(NSString *mid);

// 1.4.61 (a): PHÁP CHỨNG CỬA THAY THẾ
// ITEM — CHỈ GHI LOG, KHÔNG ĐỔI HÀNH
// VI. Log máy thật của 1.4.60 (ZUS18)
// chốt khâu giữ ở cửa parser chạy 0
// lần cả phiên: sau thu hồi, item
// không quay lại cửa parser trong
// trạng thái đã thu hồi — Zalo dựng
// lại item hiển thị từ hàng dữ liệu
// qua một đường khác. Điểm dựng lại
// chưa từng kiểm chứng còn lại là
// cửa thay thế item của provider
// (BaseChatTVC.provider:didUndoItem:
// replaceByNewItem:) — móc viết-lại
// ở ngay dưới đã gắn ở cửa này từ
// 1.4.26, thân móc hiện tại CHỈ nuốt
// lệnh undo ở tầng hiển thị cho media
// đã ghi sổ (entity của item cũ là
// media + có mã thì ghi sổ media +
// gắn huy hiệu cho item rồi KHÔNG
// gọi gốc), ngoài ra cho gốc chạy
// nguyên — với tin chữ móc là đường
// cho-qua thuần tuý; và nó chưa bao
// giờ ghi một lần chạy nào. Hàm này
// chạy ở ĐẦU móc, TRƯỚC mọi quyết
// định (kể cả cổng viết-lại), mỗi lần
// cửa chạy: tham số của cửa theo mã
// hoá đã kiểm chứng (v40@0:8@16@24
// @32 — ba tham số đều là object) là
// provider, item bị thu hồi (cũ),
// item thay thế (mới) — đúng thứ tự
// chữ ký của móc. Đọc PHÒNG THỦ như
// các khâu pháp chứng sẵn có: mã hai
// item bằng chuỗi trích phía item
// của pháp chứng (ZUSRecallItem
// MessageID, qua chốt hợp lệ 1.4.55
// khi in), trạng thái chữ của hai
// entity (độ dài + có phải dòng thu
// hồi + 30 ký tự đầu), cờ đã thu
// hồi/xoá của item mới, bản sao theo
// mã item mới có trong tầm tay hay
// không (kho riêng → kho thu hồi,
// ghi rõ nguồn) và chữ item mới có
// bằng bản sao không. Không ghi gì
// xuống đâu, không đổi giá trị trả
// về — thân móc ở dưới giữ nguyên
// từng dòng.
static void ZUSReplaceForensicLog(id item, id newItem) {
    @try {
        NSString *oldMid = ZUSRecallItemMessageID(item);
        NSString *newMid = ZUSRecallItemMessageID(newItem);
        id oldEntity = ZUSVaultEntityOfItem(item);
        id newEntity = ZUSVaultEntityOfItem(newItem);
        NSString *oldText = ZUSRewriteEntityText(oldEntity);
        NSString *newText = ZUSRewriteEntityText(newEntity);
        NSString *original = nil;
        NSString *src = @"không";
        if (ZUSRewriteTextIdValid(newMid)) {
            NSString *o1 = ZUSRewriteStoredOriginal(newMid);
            if (o1.length && !ZUSRewriteIsPlaceholder(o1)) { original = o1; src = @"kho riêng"; }
            else {
                NSString *o2 = ZUSRewriteVaultOriginal(newMid);
                if (o2.length && !ZUSRewriteIsPlaceholder(o2)) { original = o2; src = @"kho thu hồi"; }
            }
        }
        NSString *oldHead = oldText.length > 30 ? [oldText substringToIndex:30] : (oldText ?: @"");
        NSString *newHead = newText.length > 30 ? [newText substringToIndex:30] : (newText ?: @"");
        ZUSLog(@"pháp chứng thay thế: mã cũ=%@, mã mới=%@ | chữ cũ: dài %lu, dòng thu hồi=%d, đầu \"%@\" | chữ mới: dài %lu, dòng thu hồi=%d, đầu \"%@\" | cờ thu hồi/xoá của item mới=%d | bản sao theo mã mới: %@ | chữ mới bằng bản sao=%d",
               ZUSRewriteTextIdValid(oldMid) ? oldMid : @"không mã",
               ZUSRewriteTextIdValid(newMid) ? newMid : @"không mã",
               (unsigned long)(oldText ? oldText.length : 0), (int)ZUSRewriteIsPlaceholder(oldText), oldHead,
               (unsigned long)(newText ? newText.length : 0), (int)ZUSRewriteIsPlaceholder(newText), newHead,
               (int)ZUSRewriteItemIsUndoOrDelete(newItem), src,
               (original && newText && [newText isEqualToString:original]) ? 1 : 0);
    } @catch (NSException *e) {}
}

static void ZUSRewriteProviderUndo(id rcv, SEL _cmd, id provider, id item, id newItem) {
    // 1.4.61 (a): pháp chứng cửa thay thế —
    // chỉ ghi log, chạy trước mọi quyết
    // định; thân móc dưới đây giữ nguyên.
    ZUSReplaceForensicLog(item, newItem);
    if (ZUSRewriteGate()) {
        @try {
            __unsafe_unretained id entity = ZUSVaultEntityOfItem(item);
            if (entity && ZUSRewriteIsMediaEntity(entity)) {
                NSString *mid = ZUSRewriteMessageId(entity);
                if (mid.length) {
                    ZUSRewriteRecordMediaId(mid);
                    ZUSRewriteBadgeForItem(item);
                    return; // nuốt lệnh undo ở tầng hiển thị cho media đã ghi sổ
                }
            }
        } @catch (NSException *e) {}
    }
    if (gRewriteOrigProviderUndo) gRewriteOrigProviderUndo(rcv, _cmd, provider, item, newItem);
}

// ----- 1.4.56 (a): cơ chế B — tra mã phía item; 1.4.58 (a): cơ chế C — hiện bản sao bằng ghi entity -----
// Chuỗi trích mã PHÍA ITEM: bản sao đúng thứ tự của
// khâu cất kho (ZUSVaultCaptureImpl — khoá phẳng
// trên item: messageId / msgId / globalId /
// globalMsgId / msgGlobalId / clientId / messageID
// / id, chỉ nhận chữ/số thuần; hụt thì messageId
// phẳng của entity; hụt nữa thì bộ mã entity qua
// ZUSVaultEntityID). Hàm này CHỈ ĐỌC, không cất
// gì — lõi kho giữ nguyên từng dòng.
static NSString *ZUSRewriteItemMessageId(id item) {
    if (!item) return nil;
    static NSArray *idKeys = nil;
    if (!idKeys) idKeys = @[@"messageId", @"msgId", @"globalId", @"globalMsgId", @"msgGlobalId", @"clientId", @"messageID", @"id"];
    for (NSString *k in idKeys) {
        id v = nil;
        @try { v = [item valueForKey:k]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]] && [v length]) return v;
        if ([v isKindOfClass:[NSNumber class]]) return [v stringValue];
    }
    __unsafe_unretained id entity = ZUSVaultEntityOfItem(item);
    if (entity) {
        id v = nil;
        @try { v = [entity valueForKey:@"messageId"]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSString class]] && [v length]) return v;
        if ([v isKindOfClass:[NSNumber class]]) return [v stringValue];
        NSString *eid = ZUSVaultEntityID(entity);
        if (eid.length) return eid;
    }
    return nil;
}

// Tra sổ huy hiệu tin chữ THEO MÃ (bản theo-mã của
// ZUSRewriteIsRecordedText vốn tra theo entity) —
// cùng tập, cùng khoá, cùng chốt hợp lệ 1.4.55.
static BOOL ZUSRewriteTextIdIsRecorded(NSString *mid) {
    if (!ZUSRewriteTextIdValid(mid)) return NO;
    ZUSRewriteLoadTextIds();
    @synchronized (gRewriteTextIds) {
        return [gRewriteTextIds containsObject:mid];
    }
}


// 1.4.57 (a): ĐỌC THẲNG KHO THU HỒI theo mã tin.
// Kho bền của kho thu hồi là object đọc qua
// ZUSReadObject(ZUS_KEY_VAULT) (khoá "recallVault"
// trong ZUSShared.h): một NSArray các bản ghi
// NSDictionary mà chính màn hình Kho thu hồi đọc
// để hiện danh sách (zus_showVault đọc y hệt).
// Mỗi bản ghi cất ở ZUSVaultCaptureImpl mang
// khoá trùng "dkey" = "id:<mã tin>" khi trích
// được mã và trường "text" là nội dung gốc. Hàm
// này CHỈ ĐỌC: quét tìm bản ghi có dkey khớp
// "id:<mã>" và trả trường "text" của nó — không
// đụng một dòng ghi/cất nào của kho. Đây là
// nguồn lấp đúng điểm mù của 1.4.56: các tin tự
// thu hồi bóc mã ở cửa viết-lại ra mã rác nên
// không có bản sao trong kho riêng, nhưng kho
// thu hồi đã cất chúng từ trước dưới MÃ PHÍA
// ITEM thật (bằng chứng log ZUS14: khoá
// id:8563888873843, id:8563837134092…).
static NSString *ZUSRewriteVaultOriginal(NSString *mid) {
    if (!ZUSRewriteTextIdValid(mid)) return nil;
    id v = ZUSReadObject(ZUS_KEY_VAULT);
    if (![v isKindOfClass:[NSArray class]]) return nil;
    NSString *want = [@"id:" stringByAppendingString:mid];
    for (id e in (NSArray *)v) {
        if (![e isKindOfClass:[NSDictionary class]]) continue;
        if (![e[@"dkey"] isEqualToString:want]) continue;
        id t = e[@"text"];
        if ([t isKindOfClass:[NSString class]] && [t length]) return t;
    }
    return nil;
}

// Đọc cờ "đã thu hồi hoặc đã xoá" ngay trên
// item (thuộc tính isMessageUndoOrDelete —
// pháp chứng 1.4.51 đọc đúng trường này bằng
// valueForKey: trong dấu vân tay và chốt nó
// là tín hiệu phân biệt thu hồi thật: =1 đúng
// ở các tin đã thu hồi, =0 ở mọi lượt phân
// tích thường). CHỈ ĐỌC, trong @try/@catch.
static BOOL ZUSRewriteItemIsUndoOrDelete(id item) {
    if (!item) return NO;
    id v = nil;
    @try { v = [item valueForKey:@"isMessageUndoOrDelete"]; } @catch (NSException *e) {}
    return [v isKindOfClass:[NSNumber class]] ? [v boolValue] : NO;
}

// 1.4.60 (a) CƠ CHẾ C — GIỮ TIN Ở CỬA
// PARSER (sau gốc): gọi từ móc chung
// NGAY SAU khi cửa parser tin chữ
// (MessageTableItem.updateUndoWithParser:)
// được nhả cho gốc chạy xong — gốc đã
// áp trạng thái thu hồi lên item, và
// item + entity + MÃ PHÍA ITEM THẬT +
// trạng thái sau thu hồi đều đang có
// trong tay tại đúng điểm này (pháp
// chứng thu hồi vẫn trích đúng mã thật
// của tin từ chính item này). Đây là
// điểm giữ còn thiếu của cơ chế C:
// log ZUS17 của 1.4.59 chốt khâu giữ
// tại cửa viết-lại chạy thông nhưng
// Zalo dựng lại item từ hàng dữ liệu
// (đã ghi thu hồi thật nhờ cửa ghi DB
// đã nhả) ngay sau đó, đè mất entity
// vừa vá; còn khâu hiển thị im lặng.
// Mọi lần dựng lại tin — thu hồi trực
// tiếp lẫn nạp từ dữ liệu khi mở app
// — đều phải qua cửa parser này, nên
// giữ tại đây là được áp lại mỗi lần
// dựng. Kỷ luật như khâu hiển thị C:
// mã phía item (đúng chuỗi trích của
// pháp chứng/khâu cất kho) qua chốt
// hợp lệ 1.4.55; trạng thái thu hồi =
// chữ entity là dòng thu hồi HOẶC cờ
// isMessageUndoOrDelete trên item
// bật; nguồn bản sao: kho riêng của
// lớp viết-lại → kho thu hồi (nguồn
// kho thì cất thêm vào kho riêng theo
// mã này cho các lượt sau); ghi vào
// entity của item đúng khuôn 1.4.35
// (chỉ ghi khi chữ thật sự đổi, xoá
// mentionString/rtfString, set
// needUpdateSize khi đổi) — chỉ ở bộ
// nhớ, không ghi xuống dữ liệu bền;
// ghi mã vào sổ huy hiệu tin chữ tại
// chỗ. Trạng thái thu hồi mà không
// có bản sao ở đâu: log một lần mỗi
// phiên. Mã rác hoặc không ở trạng
// thái thu hồi: im lặng tuyệt đối.
static void ZUSRewriteParserDoorRestore(id item) {
    if (!item) return;
    NSString *mid = ZUSRecallItemMessageID(item);
    if (!ZUSRewriteTextIdValid(mid)) return;
    id entity = ZUSVaultEntityOfItem(item);
    if (!entity) return;
    NSString *cur = ZUSRewriteEntityText(entity);
    BOOL undoState = ZUSRewriteIsPlaceholder(cur) || ZUSRewriteItemIsUndoOrDelete(item);
    if (!undoState) return;
    NSString *original = ZUSRewriteStoredOriginal(mid);
    BOOL fromVault = NO;
    if (!original.length || ZUSRewriteIsPlaceholder(original)) {
        original = ZUSRewriteVaultOriginal(mid);
        fromVault = (original.length && !ZUSRewriteIsPlaceholder(original));
    }
    if (!original.length || ZUSRewriteIsPlaceholder(original)) {
        static BOOL logged = NO;
        if (!logged) { logged = YES; ZUSLog(@"viết-lại C: cửa parser — tin %@ đã thu hồi, không có bản sao", mid); }
        return;
    }
    if (fromVault) ZUSRewriteStoreOriginal(mid, original);
    BOOL changed = ![cur isEqualToString:original];
    if (changed) { @try { [entity setValue:original forKey:@"message"]; } @catch (NSException *e) {} }
    @try { [entity setValue:nil forKey:@"mentionString"]; } @catch (NSException *e) {}
    @try { [entity setValue:nil forKey:@"rtfString"]; } @catch (NSException *e) {}
    if (changed) { @try { [entity setValue:@YES forKey:@"needUpdateSize"]; } @catch (NSException *e) {} }
    ZUSRewriteRecordTextId(mid);
    if (changed) {
        static BOOL logged = NO;
        if (!logged) { logged = YES; ZUSLog(@"viết-lại C: đã giữ tin ở cửa parser (id=%@)", mid); }
    }
}

// 1.4.58 (a) CƠ CHẾ C — HIỆN BẢN SAO BẰNG
// GHI VÀO ENTITY LÚC HIỂN THỊ (thay hẳn khâu
// thay chữ trên nhãn view của cơ chế B ở
// 1.4.56/1.4.57 — hàm tìm nhãn bong bóng
// của hai bản đó ĐÃ XOÁ HẲN: bằng
// chứng dump pháp chứng bong bóng 1.4.51
// cho thấy nhãn chữ chính không có khung
// thật trong ô tại thời điểm hiển thị, và
// log ZUS15 chốt khâu thay nhãn chạy 0
// lần). Cách C giữ phần "thật" của B (thu
// hồi đã ghi vào dữ liệu Zalo ở các cửa đã
// nhả) và lấy phần hiển thị đã chứng minh
// của cơ chế A: ghi nội dung gốc vào
// ENTITY trong bộ nhớ ngay tại lượt hiển
// thị, đúng kỷ luật ghi có điều kiện
// 1.4.35 của nhánh khôi phục trước 1.4.56
// (chỉ ghi khi chữ thật sự đổi, xoá
// mentionString/rtfString, set
// needUpdateSize khi đổi để ô hiển thị lại
// và tự đo lại kích thước). Ghi chỉ ở bộ
// nhớ — ZUS không ghi gì xuống dữ liệu
// bền: tắt tweak, Zalo nạp lại từ dữ liệu
// của nó là thấy đúng dòng thu hồi như
// Zalo đã ghi. Điều kiện chạy: (i) mã tin
// hợp lệ (phía item trước, hụt thì phía
// entity; chốt 1.4.55); (ii) tin đang ở
// trạng thái thu hồi — chữ entity là dòng
// thu hồi, HOẶC cờ isMessageUndoOrDelete
// trên item bật mà có bản sao và chữ hiện
// tại khác bản sao; (iii) có bản sao theo
// thứ tự nguồn: kho riêng của lớp viết-lại
// → kho thu hồi (hàm đọc 1.4.57). Đủ điều
// kiện: ghi entity, ghi mã vào sổ huy hiệu
// tin chữ ngay tại chỗ, gắn huy hiệu đỏ
// bằng đúng hàm sẵn có — cùng cách 1.4.54
// (huy hiệu do lượt hiển thị gắn; ở đây
// gắn ngay trong hàm này ngay sau khi ghi,
// và các lượt sau nhánh "đã ghi sổ" ở móc
// hiển thị cùng hàm này gắn lại). Tin đã ở
// trạng thái thu hồi mà KHÔNG có bản sao ở
// đâu: ghi log một lần mỗi phiên. Lượt
// hiển thị sau mà entity đã mang sẵn đúng
// bản sao và mã đã ghi sổ thì chỉ gắn lại
// huy hiệu, không ghi lại chữ — bong bóng
// không nhảy.
static void ZUSRewriteDisplayRestoreC(id cell, id item, id entity) {
    NSString *mid = ZUSRewriteItemMessageId(item);
    if (!ZUSRewriteTextIdValid(mid)) {
        NSString *emid = ZUSRewriteMessageId(entity);
        if (ZUSRewriteTextIdValid(emid)) mid = emid;
    }
    if (!ZUSRewriteTextIdValid(mid)) return;
    NSString *cur = ZUSRewriteEntityText(entity);
    NSString *original = ZUSRewriteStoredOriginal(mid);
    BOOL fromVault = NO;
    if (!original.length || ZUSRewriteIsPlaceholder(original)) {
        original = ZUSRewriteVaultOriginal(mid);
        fromVault = (original.length && !ZUSRewriteIsPlaceholder(original));
    }
    BOOL hasOriginal = (original.length && !ZUSRewriteIsPlaceholder(original));
    BOOL recorded = ZUSRewriteTextIdIsRecorded(mid);
    // Đã khôi phục từ lượt hiển thị trước:
    // entity đang mang đúng bản sao và mã đã
    // ghi sổ — chỉ gắn lại huy hiệu, tuyệt
    // đối không ghi lại chữ (bong bóng nhảy
    // là lỗi đã xử ở 1.4.35).
    if (hasOriginal && recorded && [cur isEqualToString:original]) {
        ZUSRewriteApplyBadge(cell);
        return;
    }
    BOOL recalled = ZUSRewriteIsPlaceholder(cur);
    if (!recalled && hasOriginal && ![cur isEqualToString:original] && ZUSRewriteItemIsUndoOrDelete(item)) recalled = YES;
    if (!recalled) return;
    if (!hasOriginal) {
        static BOOL logged = NO;
        if (!logged) { logged = YES; ZUSLog(@"viết-lại C: tin %@ đã thu hồi nhưng không có bản sao", mid); }
        return;
    }
    // Kỷ luật ghi 1.4.35 (khuôn của nhánh
    // khôi phục ≤1.4.55): chỉ ghi khi chữ
    // thật sự đổi; xoá cache mention/RTF
    // như cũ; set needUpdateSize chỉ khi
    // đổi để ô hiển thị lại ngay và tự đo
    // lại kích thước bong bóng.
    BOOL zusCChanged = ![cur isEqualToString:original];
    if (zusCChanged) { @try { [entity setValue:original forKey:@"message"]; } @catch (NSException *e) {} }
    @try { [entity setValue:nil forKey:@"mentionString"]; } @catch (NSException *e) {}
    @try { [entity setValue:nil forKey:@"rtfString"]; } @catch (NSException *e) {}
    if (zusCChanged) { @try { [entity setValue:@YES forKey:@"needUpdateSize"]; } @catch (NSException *e) {} }
    if (!recorded) ZUSRewriteRecordTextId(mid);
    ZUSRewriteApplyBadge(cell);
    if (zusCChanged) {
        if (fromVault) {
            static BOOL logged = NO;
            if (!logged) { logged = YES; ZUSLog(@"viết-lại C: đã hiện bản sao (ghi entity) cho tin %@ (nguồn: kho thu hồi)", mid); }
        } else {
            static BOOL logged = NO;
            if (!logged) { logged = YES; ZUSLog(@"viết-lại C: đã hiện bản sao (ghi entity) cho tin %@ (nguồn: kho riêng)", mid); }
        }
    }
}

// 1.4.60 (a): LƯỢT GẮN HUY HIỆU RIÊNG
// cho tin chữ ĐÃ GIỮ — chạy trong móc
// hiển thị SAU khâu khôi phục C ở trên
// (khâu đó giữ nguyên từng dòng). Khe
// hở của 1.4.59: tin giữ ngay tại cửa
// viết-lại (hoặc ở cửa parser) thì chữ
// entity bằng đúng nội dung gốc, mà
// mọi nhánh gắn huy hiệu trước đây
// đều chờ chữ là dòng thu hồi nên
// viên đỏ không bao giờ được gắn cho
// các tin đó. Lượt này chỉ gắn, không
// ghi chữ: mã phía item hợp lệ + có
// trong sổ huy hiệu tin chữ + có bản
// sao đã cất + chữ entity đang bằng
// đúng bản sao → gắn viên đỏ bằng
// đúng hàm sẵn có (hàm tự chống gắn
// trùng theo tag; gỡ khi ô tái dùng
// đã có móc prepareForReuse lo).
static void ZUSRewriteDisplayBadgePass(id cell, id item, id entity) {
    NSString *mid = ZUSRewriteItemMessageId(item);
    if (!ZUSRewriteTextIdValid(mid)) {
        NSString *emid = ZUSRewriteMessageId(entity);
        if (ZUSRewriteTextIdValid(emid)) mid = emid;
    }
    if (!ZUSRewriteTextIdValid(mid)) return;
    if (!ZUSRewriteTextIdIsRecorded(mid)) return;
    NSString *original = ZUSRewriteStoredOriginal(mid);
    if (!original.length || ZUSRewriteIsPlaceholder(original)) original = ZUSRewriteVaultOriginal(mid);
    if (!original.length || ZUSRewriteIsPlaceholder(original)) return;
    NSString *cur = ZUSRewriteEntityText(entity);
    if (![cur isEqualToString:original]) return;
    ZUSRewriteApplyBadge(cell);
    static BOOL logged = NO;
    if (!logged) { logged = YES; ZUSLog(@"viết-lại C: đã gắn huy hiệu cho tin đã giữ (id=%@)", mid); }
}

// 1.4.61 (a): PHÁP CHỨNG IM LẶNG PHÍA
// HIỂN THỊ — CHỈ GHI LOG. Ba phiên cơ
// chế C liên tiếp (1.4.58/1.4.59/
// 1.4.60) lưới hiển thị im lặng hoàn
// toàn sau sự kiện thu hồi: không
// khôi phục, không gắn huy hiệu,
// không ghi chú thiếu bản sao. Hàm
// này chạy ở CUỐI nhánh tin chữ của
// móc hiển thị, sau khâu khôi phục C
// và lượt gắn huy hiệu ở trên: mã
// phía item (cùng chuỗi trích của
// hai khâu đó, hụt thì mã phía
// entity; qua chốt hợp lệ 1.4.55)
// hợp lệ + CÓ trong sổ huy hiệu tin
// chữ, mà trên ô vẫn không có viên
// đỏ nào (tìm theo tag 0x5A555242
// trong cây con của ô — đúng cách
// móc tái dùng vẫn tìm) thì cả hai
// khâu trên đều đã không bắt được
// tin này: ghi MỘT dòng cho mỗi mã
// trong phiên, kèm trạng thái chữ
// entity lúc đó (dòng thu hồi / bằng
// đúng bản sao / khác) và có bản sao
// trong tầm tay hay không (kho riêng
// → kho thu hồi). Chỉ đọc + ghi log;
// mọi nhánh sẵn có giữ nguyên từng
// dòng. Tập mã đã ghi log nạp một
// lần bằng dispatch_once + khoá
// @synchronized (kỷ luật 1.4.47).
static void ZUSDisplaySilenceForensic(id cell, id item, id entity) {
    NSString *mid = ZUSRewriteItemMessageId(item);
    if (!ZUSRewriteTextIdValid(mid)) {
        NSString *emid = ZUSRewriteMessageId(entity);
        if (ZUSRewriteTextIdValid(emid)) mid = emid;
    }
    if (!ZUSRewriteTextIdValid(mid)) return;
    if (!ZUSRewriteTextIdIsRecorded(mid)) return;
    if ([cell isKindOfClass:[UIView class]] && [(UIView *)cell viewWithTag:0x5A555242]) return;
    static NSMutableSet *logged = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ logged = [NSMutableSet set]; });
    @synchronized (logged) {
        if ([logged containsObject:mid]) return;
        [logged addObject:mid];
    }
    NSString *cur = ZUSRewriteEntityText(entity);
    NSString *original = ZUSRewriteStoredOriginal(mid);
    if (!original.length || ZUSRewriteIsPlaceholder(original)) original = ZUSRewriteVaultOriginal(mid);
    BOOL hasOriginal = (original.length && !ZUSRewriteIsPlaceholder(original));
    NSString *state = @"khác";
    if (ZUSRewriteIsPlaceholder(cur)) state = @"placeholder";
    else if (hasOriginal && [cur isEqualToString:original]) state = @"bằng bản sao";
    ZUSLog(@"pháp chứng hiển thị: tin đã ghi sổ nhưng lưới không bắt (id=%@, trạng thái=%@, có bản sao=%@)", mid, state, hasOriginal ? @"có" : @"không");
}

static void (*gRewriteOrigDisplay)(id, SEL, id, BOOL) = NULL;
static void ZUSRewriteDisplay(id rcv, SEL _cmd, id item, BOOL retry) {
    if (gRewriteOrigDisplay) gRewriteOrigDisplay(rcv, _cmd, item, retry);
    if (!ZUSRewriteGate()) return;
    @try {
        __unsafe_unretained id entity = ZUSVaultEntityOfItem(item);
        if (entity && ZUSRewriteIsMediaEntity(entity) && ZUSRewriteIsRecordedMedia(entity)) {
            ZUSRewriteApplyBadge(rcv);
        }
        // 1.4.54: tin CHỮ đã khôi phục (mã có trong
        // sổ huy hiệu tin chữ) cũng gắn đúng huy
        // hiệu đỏ sẵn có — cùng hàm, không sửa;
        // kỷ luật chỉ-gắn như đường media, gỡ huy
        // hiệu khi ô tái dùng đã có móc
        // prepareForReuse lo sẵn.
        if (entity && !ZUSRewriteIsMediaEntity(entity) && ZUSRewriteIsRecordedText(entity)) {
            ZUSRewriteApplyBadge(rcv);
        }
        // 1.4.58 (a): cơ chế C — tin chữ đã thu hồi
        // THẬT trong dữ liệu Zalo thì ghi bản sao
        // vào entity ngay tại lượt hiển thị này
        // (hàm ở trên; kèm huy hiệu đỏ như 1.4.54).
        if (entity && !ZUSRewriteIsMediaEntity(entity)) {
            ZUSRewriteDisplayRestoreC(rcv, item, entity);
            // 1.4.60 (a): lượt gắn huy hiệu riêng cho
            // tin đã giữ (chữ entity đã bằng bản sao
            // nên khâu khôi phục ở trên bỏ qua) —
            // chạy sau, khâu khôi phục không đổi.
            ZUSRewriteDisplayBadgePass(rcv, item, entity);
            // 1.4.61 (a): pháp chứng im lặng —
            // chỉ ghi log khi mã đã ghi sổ mà
            // không khâu nào ở trên bắt được.
            ZUSDisplaySilenceForensic(rcv, item, entity);
        }
    } @catch (NSException *e) {}
}

static void (*gRewriteOrigReuse)(id, SEL) = NULL;
static void ZUSRewriteReuse(id rcv, SEL _cmd) {
    @try {
        UIView *b = [(UIView *)rcv viewWithTag:0x5A555242];
        if (b) [b removeFromSuperview];
    } @catch (NSException *e) {}
    if (gRewriteOrigReuse) gRewriteOrigReuse(rcv, _cmd);
}

// Kiểm tra chữ ký một cửa trước khi móc: tổng số tham số
// (gồm self + _cmd), ký tự đầu kiểu của từng tham số thật,
// và ký tự đầu kiểu trả về (0 = không kiểm tra trả về).
static BOOL ZUSRewriteShapeOK(Method m, int totalArgs, const char *argTypes, char expectReturn) {
    if (!m) return NO;
    if ((int)method_getNumberOfArguments(m) != totalArgs) return NO;
    for (int i = 0; argTypes && argTypes[i]; i++) {
        char *t = method_copyArgumentType(m, (unsigned)(i + 2));
        if (!t) return NO;
        char c = t[0];
        free(t);
        if (c != argTypes[i]) return NO;
    }
    if (expectReturn) {
        char *rt = method_copyReturnType(m);
        char c = rt ? rt[0] : 0;
        if (rt) free(rt);
        if (c != expectReturn) return NO;
    }
    return YES;
}

static BOOL ZUSRewriteTryHook(Class cls, SEL sel, BOOL classMethod, IMP imp, IMP *orig,
                              int totalArgs, const char *argTypes, char expectReturn, NSString *label) {
    if (!cls || !sel || (orig && *orig)) return NO;
    Method m = classMethod ? class_getClassMethod(cls, sel) : class_getInstanceMethod(cls, sel);
    if (!m) {
        ZUSLog(@"viết-lại: không có cửa %@ (%@)", label, classMethod ? @"class" : @"instance");
        return NO;
    }
    if (!ZUSRewriteShapeOK(m, totalArgs, argTypes, expectReturn)) {
        ZUSLog(@"viết-lại: cửa %@ có chữ ký khác dự kiến (enc %s) — bỏ qua cho an toàn", label, method_getTypeEncoding(m) ?: "?");
        return NO;
    }
    Class target = classMethod ? object_getClass(cls) : cls;
    MSHookMessageEx(target, sel, imp, orig);
    ZUSLog(@"viết-lại: đã gắn %@ (%@)", label, classMethod ? @"class" : @"instance");
    return YES;
}

static void ZUSInstallRewrite(void) {
    static BOOL started = NO;
    if (started) return;
    started = YES;
    ZUSRewriteLoadMediaIds();
    ZUSRewriteLoadTextIds();
    Class undo = NSClassFromString(@"UndoChatProcessor");
    if (undo) {
        SEL usel = NSSelectorFromString(@"updateUndoMessageContent:");
        if (!ZUSRewriteTryHook(undo, usel, YES, (IMP)ZUSRewriteUpdateUndo, (IMP *)&gRewriteOrigUpdateUndo, 3, "@", 0, @"UndoChatProcessor.updateUndoMessageContent:"))
            ZUSRewriteTryHook(undo, usel, NO, (IMP)ZUSRewriteUpdateUndo, (IMP *)&gRewriteOrigUpdateUndo, 3, "@", 0, @"UndoChatProcessor.updateUndoMessageContent:");
    } else {
        ZUSLog(@"viết-lại: không có class UndoChatProcessor");
    }
    Class fileCell = NSClassFromString(@"ALFileTableItemCell");
    if (fileCell) {
        SEL dsel = NSSelectorFromString(@"deleteFileForChat:");
        if (!ZUSRewriteTryHook(fileCell, dsel, YES, (IMP)ZUSRewriteDeleteFile, (IMP *)&gRewriteOrigDeleteFile, 3, "@", 'B', @"ALFileTableItemCell.deleteFileForChat:"))
            ZUSRewriteTryHook(fileCell, dsel, NO, (IMP)ZUSRewriteDeleteFile, (IMP *)&gRewriteOrigDeleteFile, 3, "@", 'B', @"ALFileTableItemCell.deleteFileForChat:");
    } else {
        ZUSLog(@"viết-lại: không có class ALFileTableItemCell");
    }
    Class tvc = NSClassFromString(@"BaseChatTVC");
    if (tvc) {
        ZUSRewriteTryHook(tvc, NSSelectorFromString(@"provider:didUndoItem:replaceByNewItem:"), NO, (IMP)ZUSRewriteProviderUndo, (IMP *)&gRewriteOrigProviderUndo, 5, "@@@", 0, @"BaseChatTVC.provider:didUndoItem:replaceByNewItem:");
    } else {
        ZUSLog(@"viết-lại: không có class BaseChatTVC");
    }
    Class cell = NSClassFromString(@"ALChatTableItemCell");
    if (cell) {
        ZUSRewriteTryHook(cell, NSSelectorFromString(@"displayTalkTableItem:shouldRetryDownload:"), NO, (IMP)ZUSRewriteDisplay, (IMP *)&gRewriteOrigDisplay, 4, "@B", 0, @"ALChatTableItemCell.displayTalkTableItem:shouldRetryDownload:");
        ZUSRewriteTryHook(cell, NSSelectorFromString(@"prepareForReuse"), NO, (IMP)ZUSRewriteReuse, (IMP *)&gRewriteOrigReuse, 2, "", 0, @"ALChatTableItemCell.prepareForReuse");
    } else {
        ZUSLog(@"viết-lại: không có class ALChatTableItemCell");
    }
}


// 1.4.25: dò TỒN TẠI các cửa phía ZolaRK trên Zalo hiện tại —
// vòng đầu của kế hoạch gộp (anh chốt 2026-12-03). Chỉ tra
// cứu class/method + mã hoá kiểu, KHÔNG móc, KHÔNG đổi hành
// vi. Chạy tối đa 2 lượt (theo hai nhịp %ctor +1s/+7s sẵn
// có), tiền tố log "dò gộp:".
static void ZUSProbeMergeCheck(Class cls, NSString *clsName, NSString *selName, BOOL classMethod) {
    if (!cls) { ZUSLog(@"dò gộp: %@.%@ — KHÔNG có class %@", clsName, selName, clsName); return; }
    SEL sel = NSSelectorFromString(selName);
    Method m = classMethod ? class_getClassMethod(cls, sel) : class_getInstanceMethod(cls, sel);
    if (!m) { ZUSLog(@"dò gộp: %@.%@ — KHÔNG có method (%@)", clsName, selName, classMethod ? @"class" : @"instance"); return; }
    ZUSLog(@"dò gộp: %@.%@ — CÓ (%@, enc %s)", clsName, selName, classMethod ? @"class" : @"instance", method_getTypeEncoding(m) ?: "?");
}

static void ZUSProbeMergeDoors(void) {
    static int passes = 0;
    if (passes >= 2) return;
    passes++;
    ZUSLog(@"dò gộp: lượt %d — kiểm tra các cửa phía ZolaRK trên Zalo %@", passes, [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"?");
    ZUSProbeMergeCheck(NSClassFromString(@"UndoChatProcessor"), @"UndoChatProcessor", @"updateUndoMessageContent:", YES);
    ZUSProbeMergeCheck(NSClassFromString(@"UndoChatProcessor"), @"UndoChatProcessor", @"updateUndoMessageContent:", NO);
    ZUSProbeMergeCheck(NSClassFromString(@"ALFileTableItemCell"), @"ALFileTableItemCell", @"deleteFileForChat:", YES);
    ZUSProbeMergeCheck(NSClassFromString(@"BaseChatTVC"), @"BaseChatTVC", @"provider:didUndoItem:replaceByNewItem:", NO);
    ZUSProbeMergeCheck(NSClassFromString(@"ALChatTableItemCell"), @"ALChatTableItemCell", @"displayTalkTableItem:shouldRetryDownload:", NO);
    // ChatEntity: tầng cha trực tiếp + hai thuộc tính định
    // danh phía ZolaRK trông cậy (messageId/originTextRecallMsg).
    Class ce = NSClassFromString(@"ChatEntity");
    if (!ce) { ZUSLog(@"dò gộp: ChatEntity — KHÔNG có class"); return; }
    ZUSLog(@"dò gộp: ChatEntity — CÓ, lớp cha %@", NSStringFromClass(class_getSuperclass(ce)));
    for (NSString *pn in @[@"messageId", @"originTextRecallMsg"]) {
        BOOL has = NO;
        Class c = ce;
        int depth = 0;
        while (c && depth < 8 && !has) {
            unsigned pc = 0;
            objc_property_t *pl = class_copyPropertyList(c, &pc);
            for (unsigned i = 0; i < pc; i++) {
                if ([@(property_getName(pl[i])) isEqualToString:pn]) { has = YES; break; }
            }
            if (pl) free(pl);
            c = class_getSuperclass(c);
            depth++;
        }
        ZUSLog(@"dò gộp: ChatEntity thuộc tính %@ — %@", pn, has ? @"CÓ trong chuỗi lớp cha" : @"KHÔNG thấy trong chuỗi lớp cha");
    }
}

// ----- 1.3.0: gửi ảnh chất lượng gốc (dò + ép thử) -----
// Chưa có bản đồ đường gửi ảnh trong log cũ nên bản này liệt kê các hàm
// liên quan chất lượng/gốc trên các lớp chat/media/ảnh, lắp móc ép thử
// vào các hàm 0 tham số trả BOOL (cờ "gửi gốc") hoặc số thực (hệ số nén)
// — công tắc photoOriginal bật thì ép về gốc/1.0, tắt thì cho qua nguyên.
static BOOL gPhotoProbed = NO;
static NSMutableDictionary *gPhotoOrigs = nil;

static BOOL ZUSPhotoBoolHook(__unsafe_unretained id self, SEL _cmd) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gPhotoOrigs[key] pointerValue];
    BOOL r = orig ? ((BOOL (*)(__unsafe_unretained id, SEL))orig)(self, _cmd) : NO;
    if (gPhotoOriginal) {
        static int lg = 0;
        if (lg++ < 5) ZUSLog(@"ảnh gốc: %@ gốc=%d -> ép YES", key, r);
        return YES;
    }
    return r;
}

static double ZUSPhotoQualityHook(__unsafe_unretained id self, SEL _cmd) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gPhotoOrigs[key] pointerValue];
    double r = orig ? ((double (*)(__unsafe_unretained id, SEL))orig)(self, _cmd) : 0.8;
    if (gPhotoOriginal) {
        static int lg = 0;
        if (lg++ < 5) ZUSLog(@"ảnh gốc: %@ gốc=%.2f -> ép 1.0", key, r);
        return 1.0;
    }
    return r;
}

static void ZUSInstallPhotoOriginal(void) {
    if (gPhotoProbed) return;
    if (!gPhotoOrigs) gPhotoOrigs = [NSMutableDictionary dictionary];
    @try {
        int logged = 0, hooked = 0;
        unsigned cc = 0;
        Class *classes = objc_copyClassList(&cc);
        for (unsigned i = 0; i < cc && logged < 80; i++) {
            NSString *cn = NSStringFromClass(classes[i]);
            if (!ZUSClassIsZaloImage(classes[i])) continue;
            NSString *cl = [cn lowercaseString];
            if (!([cl containsString:@"photo"] || [cl containsString:@"image"] || [cl containsString:@"chat"] || [cl containsString:@"media"])) continue;
            unsigned mc = 0;
            Method *ml = class_copyMethodList(classes[i], &mc);
            for (unsigned j = 0; j < mc && logged < 80; j++) {
                Method m = ml[j];
                NSString *sn = NSStringFromSelector(method_getName(m));
                NSString *sl = [sn lowercaseString];
                if (!([sl containsString:@"original"] || [sl containsString:@"quality"] || [sl containsString:@"compress"] || [sl containsString:@"hd"])) continue;
                if ([sl containsString:@"set"] || [sl containsString:@"update"] || [sl containsString:@"did"]) continue;
                NSString *e = [NSString stringWithUTF8String:method_getTypeEncoding(m) ?: ""];
                int argc = (int)method_getNumberOfArguments(m) - 2;
                ZUSLog(@"ảnh gốc: ứng viên %@.%@ enc=%@", cn, sn, e);
                logged++;
                if (argc != 0 || hooked >= 6) continue;
                NSString *key = [NSString stringWithFormat:@"%@|%@", cn, sn];
                if (gPhotoOrigs[key]) continue;
                void *orig = NULL;
                if ([e hasPrefix:@"B"] || [e hasPrefix:@"c"]) MSHookMessageEx(classes[i], method_getName(m), (IMP)ZUSPhotoBoolHook, (IMP *)&orig);
                else if ([e hasPrefix:@"d"] || [e hasPrefix:@"f"]) MSHookMessageEx(classes[i], method_getName(m), (IMP)ZUSPhotoQualityHook, (IMP *)&orig);
                if (orig) { gPhotoOrigs[key] = [NSValue valueWithPointer:orig]; hooked++; ZUSLog(@"ảnh gốc: đã lắp móc ép chất lượng vào %@", key); }
            }
            free(ml);
        }
        free(classes);
        if (logged || hooked) gPhotoProbed = YES;
        ZUSLog(@"ảnh gốc: dò xong — %d ứng viên, %d móc ép chất lượng", logged, hooked);
    } @catch (NSException *e) { ZUSLog(@"ảnh gốc: lỗi dò: %@", e.name); }
}

// ----- 1.3.0: thêm emoji react (dò + chèn thử) -----
// React của Zalo mang theo chuỗi biểu tượng (iconReactString trong log
// 1.0.3) nên còn hy vọng: bản này liệt kê các lớp/hàm react, lắp móc vào
// hàm trả danh sách react (0 tham số) — công tắc moreEmoji bật thì chèn
// thêm emoji vào danh sách nếu phần tử là chuỗi. Phía server có chấp
// nhận emoji lạ hay không, log + test thật mới trả lời được.
static BOOL gEmojiProbed = NO;
static NSMutableDictionary *gEmojiOrigs = nil;

static id ZUSEmojiListHook(id self, SEL _cmd) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gEmojiOrigs[key] pointerValue];
    id r = orig ? ((id (*)(id, SEL))orig)(self, _cmd) : nil;
    @try {
        static BOOL sampleLogged = NO;
        if (!sampleLogged && [r isKindOfClass:[NSArray class]] && [r count]) {
            sampleLogged = YES;
            id e0 = r[0];
            NSMutableArray *props = [NSMutableArray array];
            if (![e0 isKindOfClass:[NSString class]]) {
                unsigned pc = 0;
                objc_property_t *pl = class_copyPropertyList(object_getClass(e0), &pc);
                for (unsigned i = 0; i < pc; i++) [props addObject:@(property_getName(pl[i]))];
                free(pl);
            }
            ZUSLog(@"emoji react: danh sách mẫu — phần tử lớp %@, thuộc tính: %@, giá trị đầu: %@", NSStringFromClass(object_getClass(e0)), [props componentsJoinedByString:@", "], [e0 description]);
        }
        if (gMoreEmoji && [r isKindOfClass:[NSArray class]] && [r count] && [r[0] isKindOfClass:[NSString class]]) {
            NSArray *extra = @[@"😆", @"😮", @"😢", @"😡", @"👏", @"🔥"];
            NSMutableArray *out = [r mutableCopy];
            for (NSString *e in extra) if (![out containsObject:e]) [out addObject:e];
            if (out.count != [r count]) ZUSLog(@"emoji react: đã chèn thêm %lu emoji vào danh sách react", (unsigned long)(out.count - [r count]));
            return out;
        }
    } @catch (NSException *e) {}
    return r;
}

static void ZUSInstallEmojiProbe(void) {
    if (gEmojiProbed) return;
    gEmojiProbed = YES;
    if (!gEmojiOrigs) gEmojiOrigs = [NSMutableDictionary dictionary];
    @try {
        int logged = 0, hooked = 0;
        unsigned cc = 0;
        Class *classes = objc_copyClassList(&cc);
        for (unsigned i = 0; i < cc && logged < 100; i++) {
            NSString *cn = NSStringFromClass(classes[i]);
            if (!ZUSClassIsZaloImage(classes[i])) continue;
            NSString *cl = [cn lowercaseString];
            if (![cl containsString:@"react"] && ![cl containsString:@"emotion"]) continue;
            unsigned mc = 0;
            Method *ml = class_copyMethodList(classes[i], &mc);
            for (unsigned j = 0; j < mc && logged < 100; j++) {
                Method m = ml[j];
                NSString *sn = NSStringFromSelector(method_getName(m));
                NSString *sl = [sn lowercaseString];
                if ([sl containsString:@"react"] || [sl containsString:@"emotion"] || [sl containsString:@"emoji"]) {
                    ZUSLog(@"emoji react: ứng viên %@.%@ enc=%s", cn, sn, method_getTypeEncoding(m));
                    logged++;
                }
                int argc = (int)method_getNumberOfArguments(m) - 2;
                NSString *e = [NSString stringWithUTF8String:method_getTypeEncoding(m) ?: ""];
                if (argc == 0 && [e hasPrefix:@"@"] && hooked < 3 &&
                    ([sl containsString:@"list"] || [sl containsString:@"all"] || [sl containsString:@"items"] ||
                     [sl containsString:@"default"] || [sl containsString:@"emojis"] || [sl containsString:@"reactions"])) {
                    NSString *key = [NSString stringWithFormat:@"%@|%@", cn, sn];
                    if (!gEmojiOrigs[key]) {
                        void *orig = NULL;
                        MSHookMessageEx(classes[i], method_getName(m), (IMP)ZUSEmojiListHook, (IMP *)&orig);
                        if (orig) { gEmojiOrigs[key] = [NSValue valueWithPointer:orig]; hooked++; ZUSLog(@"emoji react: đã lắp móc danh sách vào %@", key); }
                    }
                }
            }
            free(ml);
        }
        free(classes);
        ZUSLog(@"emoji react: dò xong — %d ứng viên, %d móc danh sách", logged, hooked);
    } @catch (NSException *e) { ZUSLog(@"emoji react: lỗi dò: %@", e.name); }
}

// ----- 1.1.7: dò quảng cáo trong danh sách chat (mức dò) -----
static NSMutableDictionary *gAdOrigs = nil;
static NSMutableSet *gAdFlagged = nil;
static NSMutableDictionary *gAdHeightOrigs = nil;
static NSMutableDictionary *gAdCellOrigs = nil;
static NSMutableDictionary *gAdSizeOrigs = nil;

static BOOL ZUSAdScanCell(__unsafe_unretained id cell) {
    static NSMutableSet *logged = nil;
    if (!logged) logged = [NSMutableSet set];
    NSString *ccn = NSStringFromClass([cell class]);
    id model = nil;
    NSArray *mk = @[@"conversation", @"conversationModel", @"model", @"item", @"data", @"entity", @"object", @"viewModel", @"cellModel"];
    for (NSString *k in mk) {
        @try { model = [cell valueForKey:k]; } @catch (NSException *e) {}
        if (model) break;
    }
    NSString *combo = [NSString stringWithFormat:@"%@>%@", ccn, model ? NSStringFromClass([model class]) : @"-"];
    if (![logged containsObject:combo]) {
        [logged addObject:combo];
        if (model) {
            NSMutableArray *props = [NSMutableArray array];
            unsigned pc = 0;
            objc_property_t *pl = class_copyPropertyList([model class], &pc);
            for (unsigned i = 0; i < pc; i++) [props addObject:@(property_getName(pl[i]))];
            free(pl);
            ZUSLog(@"quảng cáo: ô %@ — model %@ — thuộc tính: %@", ccn, NSStringFromClass([model class]), [props componentsJoinedByString:@", "]);
        } else {
            ZUSLog(@"quảng cáo: ô %@ — chưa lấy được model từ ô", ccn);
        }
    }
    if (!model) return NO;
    NSArray *flags = @[@"isAds", @"isAd", @"ads", @"isSponsored", @"sponsored", @"isPromotion", @"promotion", @"isPromoted", @"isAdvertisement", @"advertisement", @"isAdsContent"];
    for (NSString *f in flags) {
        id v = nil;
        @try { v = [model valueForKey:f]; } @catch (NSException *e) {}
        if ([v isKindOfClass:[NSNumber class]] && [v boolValue]) {
            ZUSLog(@"quảng cáo: PHÁT HIỆN ô quảng cáo — %@.%@ = 1 (ô %@)", NSStringFromClass([model class]), f, ccn);
            return YES;
        }
    }
    NSString *mcn = NSStringFromClass([model class]);
    NSArray *nameHints = @[@"Ads", @"Advert", @"Sponsored", @"Promotion", @"MediaBox", @"ZCloud", @"QuangCao", @"BannerAd"];
    for (NSString *h in nameHints) {
        if ([ccn containsString:h] || [mcn containsString:h]) {
            ZUSLog(@"quảng cáo: PHÁT HIỆN theo tên lớp — ô %@, model %@", ccn, mcn);
            return YES;
        }
    }
    return NO;
}

static void ZUSAdWillDisplay(__unsafe_unretained id self, SEL _cmd, __unsafe_unretained id view, __unsafe_unretained id cell, __unsafe_unretained id ip) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gAdOrigs[key] pointerValue];
    if (orig) ((void (*)(__unsafe_unretained id, SEL, __unsafe_unretained id, __unsafe_unretained id, __unsafe_unretained id))orig)(self, _cmd, view, cell, ip);
    if (!gAdBlock) return;
    @try {
        if (ZUSAdScanCell(cell)) {
            ((UITableViewCell *)cell).hidden = YES;
            if (!gAdFlagged) gAdFlagged = [NSMutableSet set];
            [gAdFlagged addObject:[NSString stringWithFormat:@"%p|%ld-%ld", view, (long)[ip section], (long)[ip row]]];
        }
    } @catch (NSException *e) {}
}

static double ZUSAdHeightForRow(id self, SEL _cmd, id view, id ip) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gAdHeightOrigs[key] pointerValue];
    double h = orig ? ((double (*)(id, SEL, id, id))orig)(self, _cmd, view, ip) : 44.0;
    if (!gAdBlock) return h;
    @try {
        NSString *fk = [NSString stringWithFormat:@"%p|%ld-%ld", view, (long)[ip section], (long)[ip row]];
        if ([gAdFlagged containsObject:fk]) return 0.01;
    } @catch (NSException *e) {}
    return h;
}

static id ZUSAdCellForRow(id self, SEL _cmd, id view, id ip) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gAdCellOrigs[key] pointerValue];
    id cell = orig ? ((id (*)(id, SEL, id, id))orig)(self, _cmd, view, ip) : nil;
    if (!cell || !gAdBlock) return cell;
    @try {
        if (!gAdFlagged) gAdFlagged = [NSMutableSet set];
        NSString *fk = [NSString stringWithFormat:@"%p|%ld-%ld", view, (long)[ip section], (long)[ip row]];
        if (ZUSAdScanCell(cell)) {
            if (![gAdFlagged containsObject:fk]) {
                [gAdFlagged addObject:fk];
                ZUSLog(@"quảng cáo: đã đánh dấu ô %@ để thu gọn (mục %ld-%ld)", NSStringFromClass([cell class]), (long)[ip section], (long)[ip row]);
            }
            ((UITableViewCell *)cell).hidden = YES;
        } else {
            [gAdFlagged removeObject:fk];
        }
    } @catch (NSException *e) {}
    return cell;
}

static void ZUSFindTables(UIView *v, NSMutableArray *out, int depth) {
    if (!v || depth > 7) return;
    if ([v isKindOfClass:[UITableView class]]) [out addObject:v];
    for (UIView *sv in v.subviews) ZUSFindTables(sv, out, depth + 1);
}

// Vòng 2 (1.3.0): bản 1.1.7 móc willDisplayCell trên lớp của từng tab —
// InboxViewController không tự cài hàm đó nên danh sách chat không bao giờ
// được quét. Vòng này chui vào cây view của từng tab, tìm các bảng thật
// rồi móc delegate/dataSource THẬT của chúng (chiều cao + lấy ô + hiển thị).
static void ZUSAdHookTablesIn(__unsafe_unretained id vc) {
    @try {
        if (![vc isKindOfClass:[UIViewController class]]) return;
        UIView *root = ((UIViewController *)vc).viewIfLoaded;
        if (!root) return;
        NSMutableArray *tables = [NSMutableArray array];
        ZUSFindTables(root, tables, 0);
        if (!gAdHeightOrigs) gAdHeightOrigs = [NSMutableDictionary dictionary];
        if (!gAdCellOrigs) gAdCellOrigs = [NSMutableDictionary dictionary];
        if (!gAdFlagged) gAdFlagged = [NSMutableSet set];
        static NSMutableSet *loggedPairs = nil;
        if (!loggedPairs) loggedPairs = [NSMutableSet set];
        for (UITableView *tv in tables) {
            id del = tv.delegate;
            id ds = tv.dataSource;
            NSString *pair = [NSString stringWithFormat:@"%@|del:%@|ds:%@", NSStringFromClass([vc class]), del ? NSStringFromClass([del class]) : @"-", ds ? NSStringFromClass([ds class]) : @"-"];
            if (![loggedPairs containsObject:pair]) {
                [loggedPairs addObject:pair];
                ZUSLog(@"quảng cáo: bảng trong %@ — delegate %@, dataSource %@", NSStringFromClass([vc class]), del ? NSStringFromClass([del class]) : @"(không)", ds ? NSStringFromClass([ds class]) : @"(không)");
            }
            if (del) {
                Class dc = object_getClass(del);
                SEL hs = sel_registerName("tableView:heightForRowAtIndexPath:");
                if (class_getInstanceMethod(dc, hs)) {
                    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(dc), NSStringFromSelector(hs)];
                    if (!gAdHeightOrigs[key]) {
                        void *orig = NULL;
                        MSHookMessageEx(dc, hs, (IMP)ZUSAdHeightForRow, (IMP *)&orig);
                        if (orig) { gAdHeightOrigs[key] = [NSValue valueWithPointer:orig]; ZUSLog(@"quảng cáo: đã gắn móc chiều cao ô vào %@", key); }
                    }
                }
                SEL ws = sel_registerName("tableView:willDisplayCell:forRowAtIndexPath:");
                if (class_getInstanceMethod(dc, ws)) {
                    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(dc), NSStringFromSelector(ws)];
                    if (!gAdOrigs[key]) {
                        void *orig = NULL;
                        MSHookMessageEx(dc, ws, (IMP)ZUSAdWillDisplay, (IMP *)&orig);
                        if (orig) { gAdOrigs[key] = [NSValue valueWithPointer:orig]; ZUSLog(@"quảng cáo: đã gắn móc hiển thị ô (delegate thật) vào %@", key); }
                    }
                }
            }
            if (ds) {
                Class sc = object_getClass(ds);
                SEL cs = sel_registerName("tableView:cellForRowAtIndexPath:");
                if (class_getInstanceMethod(sc, cs)) {
                    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(sc), NSStringFromSelector(cs)];
                    if (!gAdCellOrigs[key]) {
                        void *orig = NULL;
                        MSHookMessageEx(sc, cs, (IMP)ZUSAdCellForRow, (IMP *)&orig);
                        if (orig) { gAdCellOrigs[key] = [NSValue valueWithPointer:orig]; ZUSLog(@"quảng cáo: đã gắn móc lấy ô vào %@", key); }
                    }
                }
            }
        }
    } @catch (NSException *e) { ZUSLog(@"quảng cáo: lỗi chui cây view: %@", e.name); }
}


// ----- 1.3.1: quảng cáo v3 -----
// Log 1.3.0: walker cũ tìm UITableView trong cây view của từng tab bằng
// viewIfLoaded — tab chưa chọn thì view chưa nạp nên bỏ qua lặng lẽ, và
// ngay tab Inbox đang chọn cũng không có UITableView nào (danh sách chat
// nhiều khả năng là UICollectionView). V3 đi từ CỬA SỔ chính (thứ đang
// thật sự hiển thị), nhận cả hai loại danh sách, và ghi sổ từng danh
// sách thấy được để log vòng sau khỏi đoán mò.
static id ZUSAdCellForItem(id self, SEL _cmd, id view, id ip) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gAdCellOrigs[key] pointerValue];
    id cell = orig ? ((id (*)(id, SEL, id, id))orig)(self, _cmd, view, ip) : nil;
    if (!cell || !gAdBlock) return cell;
    @try {
        if (!gAdFlagged) gAdFlagged = [NSMutableSet set];
        NSString *fk = [NSString stringWithFormat:@"%p|%ld-%ld", view, (long)[ip section], (long)[ip row]];
        if (ZUSAdScanCell(cell)) {
            if (![gAdFlagged containsObject:fk]) {
                [gAdFlagged addObject:fk];
                ZUSLog(@"quảng cáo: đã đánh dấu ô %@ để thu gọn (mục %ld-%ld)", NSStringFromClass([cell class]), (long)[ip section], (long)[ip row]);
            }
            ((UIView *)cell).hidden = YES;
        } else {
            [gAdFlagged removeObject:fk];
        }
    } @catch (NSException *e) {}
    return cell;
}

static CGSize ZUSAdSizeForItem(id self, SEL _cmd, id cv, id layout, id ip) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gAdSizeOrigs[key] pointerValue];
    CGSize sz = orig ? ((CGSize (*)(id, SEL, id, id, id))orig)(self, _cmd, cv, layout, ip) : CGSizeMake(50, 50);
    if (!gAdBlock) return sz;
    @try {
        NSString *fk = [NSString stringWithFormat:@"%p|%ld-%ld", cv, (long)[ip section], (long)[ip row]];
        if ([gAdFlagged containsObject:fk]) return CGSizeMake(0.01, 0.01);
    } @catch (NSException *e) {}
    return sz;
}

static void ZUSFindScrolls(UIView *v, NSMutableArray *out, int depth) {
    if (!v || depth > 12) return;
    if ([v isKindOfClass:[UITableView class]] || [v isKindOfClass:[UICollectionView class]]) [out addObject:v];
    for (UIView *sv in v.subviews) ZUSFindScrolls(sv, out, depth + 1);
}

static void ZUSAdHookScrollsIn(UIView *root, NSString *where) {
    if (!root) return;
    @try {
        NSMutableArray *scrolls = [NSMutableArray array];
        ZUSFindScrolls(root, scrolls, 0);
        if (!gAdHeightOrigs) gAdHeightOrigs = [NSMutableDictionary dictionary];
        if (!gAdCellOrigs) gAdCellOrigs = [NSMutableDictionary dictionary];
        if (!gAdSizeOrigs) gAdSizeOrigs = [NSMutableDictionary dictionary];
        if (!gAdOrigs) gAdOrigs = [NSMutableDictionary dictionary];
        if (!gAdFlagged) gAdFlagged = [NSMutableSet set];
        static NSMutableSet *seenScrolls = nil;
        if (!seenScrolls) seenScrolls = [NSMutableSet set];
        for (UIView *sv in scrolls) {
            BOOL isTable = [sv isKindOfClass:[UITableView class]];
            id del = nil, ds = nil;
            if (isTable) { del = ((UITableView *)sv).delegate; ds = ((UITableView *)sv).dataSource; }
            else { del = ((UICollectionView *)sv).delegate; ds = ((UICollectionView *)sv).dataSource; }
            NSString *triple = [NSString stringWithFormat:@"%@|%@|del:%@|ds:%@", NSStringFromClass([sv class]), where,
                                del ? NSStringFromClass([del class]) : @"-", ds ? NSStringFromClass([ds class]) : @"-"];
            if (![seenScrolls containsObject:triple]) {
                [seenScrolls addObject:triple];
                ZUSLog(@"quảng cáo: thấy %@ trong %@ — delegate %@, dataSource %@", NSStringFromClass([sv class]), where,
                       del ? NSStringFromClass([del class]) : @"(không)", ds ? NSStringFromClass([ds class]) : @"(không)");
            }
            if (del) {
                Class dc = object_getClass(del);
                if (isTable) {
                    SEL hs = sel_registerName("tableView:heightForRowAtIndexPath:");
                    if (class_getInstanceMethod(dc, hs)) {
                        NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(dc), NSStringFromSelector(hs)];
                        if (!gAdHeightOrigs[key]) {
                            void *orig = NULL;
                            MSHookMessageEx(dc, hs, (IMP)ZUSAdHeightForRow, (IMP *)&orig);
                            if (orig) { gAdHeightOrigs[key] = [NSValue valueWithPointer:orig]; ZUSLog(@"quảng cáo: đã gắn móc chiều cao ô vào %@", key); }
                        }
                    }
                } else {
                    SEL ss = sel_registerName("collectionView:layout:sizeForItemAtIndexPath:");
                    if (class_getInstanceMethod(dc, ss)) {
                        NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(dc), NSStringFromSelector(ss)];
                        if (!gAdSizeOrigs[key]) {
                            void *orig = NULL;
                            MSHookMessageEx(dc, ss, (IMP)ZUSAdSizeForItem, (IMP *)&orig);
                            if (orig) { gAdSizeOrigs[key] = [NSValue valueWithPointer:orig]; ZUSLog(@"quảng cáo: đã gắn móc kích thước ô (collection) vào %@", key); }
                        }
                    }
                }
                SEL ws = sel_registerName(isTable ? "tableView:willDisplayCell:forRowAtIndexPath:" : "collectionView:willDisplayCell:forItemAtIndexPath:");
                if (class_getInstanceMethod(dc, ws)) {
                    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(dc), NSStringFromSelector(ws)];
                    if (!gAdOrigs[key]) {
                        void *orig = NULL;
                        MSHookMessageEx(dc, ws, (IMP)ZUSAdWillDisplay, (IMP *)&orig);
                        if (orig) { gAdOrigs[key] = [NSValue valueWithPointer:orig]; ZUSLog(@"quảng cáo: đã gắn móc hiển thị ô (delegate thật) vào %@", key); }
                    }
                }
            }
            if (ds) {
                Class sc = object_getClass(ds);
                SEL cs = sel_registerName(isTable ? "tableView:cellForRowAtIndexPath:" : "collectionView:cellForItemAtIndexPath:");
                if (class_getInstanceMethod(sc, cs)) {
                    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(sc), NSStringFromSelector(cs)];
                    if (!gAdCellOrigs[key]) {
                        void *orig = NULL;
                        MSHookMessageEx(sc, cs, isTable ? (IMP)ZUSAdCellForRow : (IMP)ZUSAdCellForItem, (IMP *)&orig);
                        if (orig) { gAdCellOrigs[key] = [NSValue valueWithPointer:orig]; ZUSLog(@"quảng cáo: đã gắn móc lấy ô vào %@", key); }
                    }
                }
            }
        }
    } @catch (NSException *e) { ZUSLog(@"quảng cáo: lỗi quét danh sách: %@", e.name); }
}

static void ZUSAttachMediaLPToView(UIView *root) {
    if (!root) return;
    @try {
        UIView *scroll = nil;
        NSMutableArray *stack = [NSMutableArray arrayWithObject:root];
        while (stack.count && !scroll) {
            UIView *cur = stack.lastObject;
            [stack removeLastObject];
            if ([cur isKindOfClass:[UITableView class]] || [cur isKindOfClass:[UICollectionView class]]) { scroll = cur; break; }
            for (UIView *sub in cur.subviews) [stack addObject:sub];
        }
        if (scroll && !objc_getAssociatedObject(scroll, &kZUSMediaLPAssoc)) {
            objc_setAssociatedObject(scroll, &kZUSMediaLPAssoc, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            static ZUSInAppHandler *mediaHandler = nil;
            if (!mediaHandler) mediaHandler = [[ZUSInAppHandler alloc] init];
            UILongPressGestureRecognizer *lp = [[UILongPressGestureRecognizer alloc] initWithTarget:mediaHandler action:@selector(zu_mediaLongPress:)];
            lp.minimumPressDuration = 0.45;
            [scroll addGestureRecognizer:lp];
            ZUSLog(@"nhật ký: đã gắn ấn-giữ tải media vào %@ của màn hình Nhật ký", NSStringFromClass([scroll class]));
        }
    } @catch (NSException *e) { ZUSLog(@"nhật ký: lỗi gắn ấn-giữ: %@", e.name); }
}

static void ZUSAdWalkAndHook(void) {
    UIWindow *win = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows) if (w.isKeyWindow) { win = w; break; }
        if (win) break;
    }
    if (!win) { ZUSLog(@"quảng cáo: chưa thấy cửa sổ chính — sẽ thử lại"); return; }
    // 1.3.1: quét thẳng cây view của cửa sổ chính — bắt được danh sách
    // đang hiển thị dù nó thuộc tab/ màn hình nào, cả bảng lẫn collection.
    ZUSAdHookScrollsIn(win, @"cửa sổ chính");
    UIViewController *root = win.rootViewController;
    if (!root) return;
    NSMutableArray *tops = [NSMutableArray array];
    if ([root isKindOfClass:[UITabBarController class]]) {
        for (UIViewController *c in ((UITabBarController *)root).viewControllers) {
            UIViewController *top = c;
            if ([c isKindOfClass:[UINavigationController class]]) top = ((UINavigationController *)c).topViewController ?: c;
            if (top) [tops addObject:top];
        }
    } else [tops addObject:root];
    for (UIViewController *vc in tops) {
        Class cls = [vc class];
        ZUSLog(@"quảng cáo: màn hình tab — %@", NSStringFromClass(cls));
        const char *sels[] = {"tableView:willDisplayCell:forRowAtIndexPath:", "collectionView:willDisplayCell:forItemAtIndexPath:"};
        for (int i = 0; i < 2; i++) {
            SEL sel = sel_registerName(sels[i]);
            if (!class_getInstanceMethod(cls, sel)) continue;
            NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(cls), NSStringFromSelector(sel)];
            if (gAdOrigs[key]) continue;
            void *orig = NULL;
            MSHookMessageEx(cls, sel, (IMP)ZUSAdWillDisplay, (IMP *)&orig);
            if (orig) { gAdOrigs[key] = [NSValue valueWithPointer:orig]; ZUSLog(@"quảng cáo: đã gắn móc dò hiển thị ô vào %@", key); }
        }
        ZUSAdHookTablesIn(vc);
        if ([NSStringFromClass([vc class]) containsString:@"Timeline"]) ZUSAttachMediaLPToView(((UIViewController *)vc).viewIfLoaded);
    }
}

static void ZUSInstallAdDiscovery(void) {
    // 1.3.4: chống lắp trùng — nhánh Lite trong ZUSPrefsChanged có thể gọi
    // lại khi người dùng bật chặn quảng cáo giữa chừng (tránh xếp chồng 4
    // vòng quét cây view).
    static BOOL sAdInstallDone = NO;
    if (sAdInstallDone) return;
    sAdInstallDone = YES;
    if (!gAdOrigs) gAdOrigs = [NSMutableDictionary dictionary];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ZUSAdWalkAndHook(); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ZUSAdWalkAndHook(); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(45 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ZUSAdWalkAndHook(); });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(90 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ZUSAdWalkAndHook(); });
}



// ----- 1.3.1: dò đường lật trạng thái thu hồi -----
// Log cả ngày 11-25 (bản 1.2.2): 4/7 cửa thu hồi cháy và chặn thật
// nhưng bong bóng vẫn lật thành "đã thu hồi"; 3 cửa còn lại
// (updateDBUndo / processUndoWithSocket / _handleRecallWithData)
// không bao giờ cháy. Trạng thái thu hồi được áp ngay trên entity /
// dữ liệu khi gói đồng bộ về, updateUndoWithParser chỉ là hệ quả lúc
// parse. Vòng này: (1) census mọi hàm chứa undo/recall/revoke trên các
// lớp TableItem/Entity/Message thuộc image Zalo; (2) thử ép các
// getter BOOL 0-tham-số tên chứa "undo" về NO khi chống thu hồi đang
// bật — nếu ô tin đọc trạng thái qua một getter như vậy thì bong bóng
// giữ được nội dung.
static BOOL gUndoProbeDone = NO;
static NSMutableDictionary *gUndoGetterOrigs = nil;

static BOOL ZUSUndoBoolHook(__unsafe_unretained id self, SEL _cmd) {
    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd)];
    void *orig = [gUndoGetterOrigs[key] pointerValue];
    BOOL r = orig ? ((BOOL (*)(__unsafe_unretained id, SEL))orig)(self, _cmd) : NO;
    if (r && gEnabled && gAntiRecall && gLicensed) {
        static int n = 0;
        if (n++ < 10) ZUSLog(@"thu hồi: ép %@.%@ từ YES về NO (chống thu hồi đang bật)", NSStringFromClass(object_getClass(self)), NSStringFromSelector(_cmd));
        return NO;
    }
    return r;
}

static void ZUSInstallUndoProbe(void) {
    if (gUndoProbeDone) return;
    gUndoProbeDone = YES;
    if (!gUndoGetterOrigs) gUndoGetterOrigs = [NSMutableDictionary dictionary];
    @try {
        int logged = 0, hooked = 0;
        unsigned cc = 0;
        Class *classes = objc_copyClassList(&cc);
        for (unsigned i = 0; i < cc; i++) {
            if (!ZUSClassIsZaloImage(classes[i])) continue;
            NSString *shortN = ZUSClassShortName(classes[i]);
            NSString *sl0 = [shortN lowercaseString];
            if (!([sl0 containsString:@"tableitem"] || [sl0 containsString:@"entity"] || [sl0 containsString:@"message"])) continue;
            unsigned mc = 0;
            Method *ml = class_copyMethodList(classes[i], &mc);
            for (unsigned j = 0; j < mc; j++) {
                Method m = ml[j];
                NSString *sn = NSStringFromSelector(method_getName(m));
                NSString *sl = [sn lowercaseString];
                if (!([sl containsString:@"undo"] || [sl containsString:@"recall"] || [sl containsString:@"revoke"])) continue;
                if (logged < 120) { ZUSLog(@"thu hồi: ứng viên %@.%@ enc=%s", shortN, sn, method_getTypeEncoding(m)); logged++; }
                int argc = (int)method_getNumberOfArguments(m) - 2;
                const char *enc = method_getTypeEncoding(m);
                if (argc == 0 && enc && (enc[0] == 'B' || enc[0] == 'c') && [sl containsString:@"undo"] && hooked < 6) {
                    NSString *key = [NSString stringWithFormat:@"%@|%@", NSStringFromClass(classes[i]), sn];
                    if (!gUndoGetterOrigs[key]) {
                        void *orig = NULL;
                        MSHookMessageEx(classes[i], method_getName(m), (IMP)ZUSUndoBoolHook, (IMP *)&orig);
                        if (orig) { gUndoGetterOrigs[key] = [NSValue valueWithPointer:orig]; hooked++; ZUSLog(@"thu hồi: đã lắp móc ép getter %@", key); }
                    }
                }
            }
            free(ml);
        }
        free(classes);
        ZUSLog(@"thu hồi: dò xong đường lật trạng thái — %d ứng viên, %d móc ép getter", logged, hooked);
    } @catch (NSException *e) { ZUSLog(@"thu hồi: lỗi dò: %@", e.name); }
}

// ----- 1.2.0: popup kích hoạt (cửa sổ riêng, luôn nằm trên bảng ZUS) -----
@interface ZUSLicenseController : UIViewController
@property (nonatomic, strong) UITextField *zusField;
@property (nonatomic, strong) UILabel *zusMsg;
@property (nonatomic, strong) UILabel *zusCount;
@property (nonatomic, strong) NSTimer *zusTimer;
@property (nonatomic) int zusLeft;
@property (nonatomic, strong) UIView *zusCard;
@property (nonatomic, strong) NSLayoutConstraint *zusCardCenterY;
@end

@implementation ZUSLicenseController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.45];
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = [UIColor whiteColor];
    card.layer.cornerRadius = 16;
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:card];
    self.zusCard = card;
    self.zusCardCenterY = [card.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor];
    [NSLayoutConstraint activateConstraints:@[
        [card.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        self.zusCardCenterY,
        [card.widthAnchor constraintEqualToConstant:324],
    ]];
    UILabel *title = [[UILabel alloc] init];
    title.text = @"Kích hoạt ZUS";
    title.font = [UIFont boldSystemFontOfSize:20];
    title.textAlignment = NSTextAlignmentCenter;
    self.zusMsg = [[UILabel alloc] init];
    self.zusMsg.numberOfLines = 0;
    self.zusMsg.font = [UIFont systemFontOfSize:14];
    self.zusMsg.textColor = [UIColor darkGrayColor];
    self.zusMsg.textAlignment = NSTextAlignmentCenter;
    self.zusMsg.text = [NSString stringWithFormat:@"ZUS chưa được kích hoạt.\nMã máy của bạn: %@\nDán key kích hoạt vào ô dưới rồi bấm OK — hoặc bấm Huỷ để thoát ra lấy key.", ZUSDeviceCode()];
    self.zusField = [[UITextField alloc] init];
    self.zusField.borderStyle = UITextBorderStyleRoundedRect;
    self.zusField.placeholder = @"ZUS1-.....";
    self.zusField.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
    self.zusField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.zusField.font = [UIFont systemFontOfSize:13];
    [self.zusField.heightAnchor constraintEqualToConstant:44].active = YES;
    UIButton *ok = [UIButton buttonWithType:UIButtonTypeSystem];
    [ok setTitle:@"OK" forState:UIControlStateNormal];
    [ok setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    ok.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    ok.backgroundColor = [UIColor colorWithRed:0.0 green:0.41 blue:1.0 alpha:1.0];
    ok.layer.cornerRadius = 9;
    [ok addTarget:self action:@selector(zus_ok) forControlEvents:UIControlEventTouchUpInside];
    UIButton *cancel = [UIButton buttonWithType:UIButtonTypeSystem];
    [cancel setTitle:@"Huỷ" forState:UIControlStateNormal];
    cancel.titleLabel.font = [UIFont systemFontOfSize:16];
    [cancel addTarget:self action:@selector(zus_cancel) forControlEvents:UIControlEventTouchUpInside];
    UIStackView *btnRow = [[UIStackView alloc] initWithArrangedSubviews:@[cancel, ok]];
    btnRow.axis = UILayoutConstraintAxisHorizontal;
    btnRow.distribution = UIStackViewDistributionFillEqually;
    btnRow.spacing = 12;
    [ok.heightAnchor constraintEqualToConstant:44].active = YES;
    self.zusCount = [[UILabel alloc] init];
    self.zusCount.font = [UIFont systemFontOfSize:12];
    self.zusCount.textColor = [UIColor grayColor];
    self.zusCount.textAlignment = NSTextAlignmentCenter;
    self.zusCount.text = @"Tự đóng sau 30 giây";
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[title, self.zusMsg, self.zusField, btnRow, self.zusCount]];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 12;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-16],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
    ]];
    self.zusLeft = 30;
    self.zusTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(zus_tick) userInfo:nil repeats:YES];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(zus_kbShow:) name:UIKeyboardWillShowNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(zus_kbHide:) name:UIKeyboardWillHideNotification object:nil];
}

// Bàn phím hiện lên thì tự nâng thẻ popup lên đủ cao để ô dán key và
// nút OK/Huỷ luôn nằm trên bàn phím (lỗi anh chụp ở 1.2.1: bàn phím che
// mất nửa dưới popup). Bàn phím hạ xuống thì thẻ về giữa như cũ.
- (void)zus_kbShow:(NSNotification *)n {
    CGRect kb = [n.userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    CGRect kbInView = [self.view convertRect:kb fromView:nil];
    [self.view layoutIfNeeded];
    CGFloat cardBottomAtZero = CGRectGetMaxY(self.zusCard.frame) - self.zusCardCenterY.constant;
    CGFloat shift = cardBottomAtZero - (kbInView.origin.y - 12);
    if (shift < 0) shift = 0;
    double dur = [n.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    [UIView animateWithDuration:dur animations:^{
        self.zusCardCenterY.constant = -shift;
        [self.view layoutIfNeeded];
    }];
}

- (void)zus_kbHide:(NSNotification *)n {
    double dur = [n.userInfo[UIKeyboardAnimationDurationUserInfoKey] doubleValue];
    [UIView animateWithDuration:dur animations:^{
        self.zusCardCenterY.constant = 0;
        [self.view layoutIfNeeded];
    }];
}

- (void)zus_tick {
    if (self.zusField.isFirstResponder) return;
    self.zusLeft--;
    if (self.zusLeft <= 0) { [self zus_cancel]; return; }
    self.zusCount.text = [NSString stringWithFormat:@"Tự đóng sau %d giây", self.zusLeft];
}

- (void)zus_ok {
    NSString *k = [self.zusField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!k.length) {
        self.zusMsg.text = @"Hãy dán key vào ô trên — hoặc bấm Huỷ để thoát ra lấy key.";
        return;
    }
    if (ZUSActivateWithKey(k)) {
        [self.zusTimer invalidate];
        ZUSDismissActivationPopup();
        ZUSPresentAlertTop(@"Kích hoạt thành công", [NSString stringWithFormat:@"Cảm ơn bạn!\n%@", ZUSLicenseStatusText()]);
        [[NSNotificationCenter defaultCenter] postNotificationName:@"ZUSLicenseChanged" object:nil];
    } else {
        self.zusMsg.text = @"Key chưa đúng — kiểm tra lại rồi bấm OK.";
        self.zusLeft = 30;
        self.zusCount.text = @"Tự đóng sau 30 giây";
    }
}

- (void)zus_cancel {
    [self.zusTimer invalidate];
    ZUSDismissActivationPopup();
}

- (void)dealloc {
    [self.zusTimer invalidate];
}

@end

static UIWindow *gLicWindow = nil;

static void ZUSDismissActivationPopup(void) {
    if (!gLicWindow) return;
    gLicWindow.hidden = YES;
    gLicWindow.rootViewController = nil;
    gLicWindow = nil;
}

static void ZUSShowActivationPopup(void) {
    if (gLicWindow) return;
    UIWindow *kw = nil;
    for (UIScene *sc in [UIApplication sharedApplication].connectedScenes) {
        if (![sc isKindOfClass:[UIWindowScene class]]) continue;
        for (UIWindow *w in ((UIWindowScene *)sc).windows) if (w.isKeyWindow) { kw = w; break; }
        if (kw) break;
    }
    gLicWindow = kw ? [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)kw.windowScene] : [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    gLicWindow.windowLevel = UIWindowLevelAlert + 100;
    gLicWindow.backgroundColor = [UIColor clearColor];
    gLicWindow.rootViewController = [[ZUSLicenseController alloc] init];
    gLicWindow.hidden = NO;
    ZUSLog(@"bản quyền: hiện popup kích hoạt");
}

%ctor {
    @autoreleasepool {
        gOrigs = [[NSMutableDictionary alloc] init];
        gCats = [[NSMutableDictionary alloc] init];
        gCalledOnce = [[NSMutableSet alloc] init];
        gLogLock = [[NSObject alloc] init];
        gLogFmt = [[NSDateFormatter alloc] init];
        gLogFmt.dateFormat = @"MM-dd HH:mm:ss";
        NSString *docs = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
        gLogPath = [docs stringByAppendingPathComponent:@"ZUS.log"];
        ZUSLoadPrefs();
        ZUSApplyAwake();
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, ZUSPrefsChanged,
                                        ZUS_NOTIFY, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
        ZUSInstallShieldObservers();
        ZUSInstallCaptureHooks();
        ZUSInstallTabHideHook();
        // 1.3.4 Lite: máy yếu thì bỏ qua vòng dò link + quảng cáo khi hai
        // tính năng tương ứng đang tắt (bật giữa chừng sẽ lắp ở
        // ZUSPrefsChanged); máy mạnh giữ nguyên như cũ.
        if (!gLiteMode) { ZUSInstallLinkHooks(); ZUSInstallAdDiscovery(); }
        // 1.4.17 — chỉnh DUY NHẤT một chỗ so với bộ chuẩn 1.4.10
        // (anh chốt 2026-11-28): hai mốc hẹn thưa +9s/+26s làm
        // tab thừa hiện ~9 giây lúc mở lạnh. Thay bằng chuỗi
        // thử lại mỗi 0,5 giây ngay từ đầu (0,5 -> 5 giây) rồi
        // thưa dần (+7, +9, +26 giây làm lưới cuối): mốc nào
        // bắt gặp thanh tab đã dựng xong là áp ẩn ngay, trễ
        // nhất nửa giây sau khi thanh hiện. Hàm áp vẫn là
        // ZUSApplyTabHiding nguyên bản của 1.4.10 — có chốt
        // trạng thái nên các mốc sau khi đã áp chỉ kiểm tra
        // rồi bỏ qua, không làm lại.
        {
            static const double kTabRetryDelays[] = {0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0, 7.0, 9.0, 26.0};
            for (int i = 0; i < 13; i++) {
                double d = kTabRetryDelays[i];
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(d * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ZUSApplyTabHiding(); });
            }
        }
        ZUSLog(@"ZUS 1.4.61 nạp vào Zalo (bật=%d, unseen=%d, ẩn đang nhập=%d, lite=%d)", gEnabled, gUnseen, gHideTyping, gLiteMode);
        {
            NSDictionary *fp0 = ZUSReadFilePrefs();
            id fe0 = fp0[ZUS_KEY_ENABLED];
            ZUSLog(@"nguồn cài đặt: file chung %@, khoá bật trong file: %@, hiệu lực bật=%d", fp0 ? @"đọc được" : @"KHÔNG đọc được", fe0 ? [fe0 description] : @"(chưa có)", gEnabled);
        }
        ZUSCheckZaloVersion();
        // Mốc "đã nạp" ghi thẳng vào kho prefs ngay khi ctor chạy (thêm ở 1.0.1):
        // bằng chứng tweak có chạy trong Zalo hay không, đọc được ở trang Cài đặt
        // lẫn file /var/mobile/Library/Preferences/com.anhdang.zalounseen.plist —
        // không phụ thuộc file log trong Documents của Zalo như bản 1.0.0.
        ZUSWriteSharedValue(ZUS_DIAG_CTOR, [gLogFmt stringFromDate:[NSDate date]]);
        // 1.4.51 (a): xoá tập dấu "recalledKept" của 1.4.50 ngay lần
        // chạy đầu — ghi chú đã tắt, dấu cũ không được sống sót.
        ZUSRecallKeptClearOnce();
        // Lắp móc theo danh sách trắng sau 1 giây (thử lại 7 giây sau đó cho mục
        // nào class nạp muộn; hàm đã móc rồi thì tự bỏ qua).
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            ZUSInstallWhitelist();
            ZUSInstallBubbleHunt();
            ZUSInstallOutgoingStash();
            ZUSRecallForensicCensus();
            ZUSInstallInAppButton();
            ZUSInstallStoryDownload();
            // 1.3.4 Lite: trên máy yếu, mọi vòng dò quét class (dò kho, dò
            // cuộc gọi, dò undo) và các bộ lắp tính năng phụ chỉ chạy khi
            // tính năng tương ứng đang bật — lõi 45 cửa không đổi. Tính
            // năng bật giữa chừng sẽ được lắp ở ZUSPrefsChanged.
            if (!gLiteMode) dispatch_async(dispatch_get_global_queue(QOS_CLASS_BACKGROUND, 0), ^{ ZUSProbeStore(); });
            if (!gLiteMode || gCallBlock.count) ZUSInstallCallBlock();
            if (!gLiteMode || gConfirmCall) ZUSInstallConfirmCall();
            if (!gLiteMode || gPhotoOriginal) ZUSInstallPhotoOriginal();
            if (!gLiteMode || gMoreEmoji) ZUSInstallEmojiProbe();
            if (!gLiteMode) ZUSInstallSocketProbe();
            if (!gLiteMode) ZUSProbeMergeDoors();
            if (!gLiteMode) ZUSInstallRewrite();
            if (!gLiteMode) ZUSVoiceInstall();
            if (!gLiteMode) ZUSAnonInstall();
            if (!gLiteMode) ZUSAIRInstall();
            if (!gLiteMode) ZUSInstallListBlur();
            if (!gLiteMode) ZUSInstallListMenu();
            if (!gLiteMode) ZUSInstallListSheetProbe();
            if (!gLiteMode) ZUSInstallListInboxAppear();
            if (!gLiteMode) ZUSInstallCountdownObserver();
            if (!gLiteMode) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(13 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ ZUSProbeCallFlow(); ZUSInstallUndoProbe(); });
            ZUSInstallTabBarGesture();
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(7 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                ZUSInstallWhitelist();
                ZUSInstallBubbleHunt();
                ZUSInstallOutgoingStash();
                ZUSRecallForensicCensus();
                ZUSInstallTabBarGesture();
                if (!gLiteMode || gCallBlock.count) ZUSInstallCallBlock();
                if (!gLiteMode || gConfirmCall) ZUSInstallConfirmCall();
                if (!gLiteMode || gPhotoOriginal) ZUSInstallPhotoOriginal();
                if (!gLiteMode || gMoreEmoji) ZUSInstallEmojiProbe();
                if (!gLiteMode) ZUSInstallSocketProbe();
            if (!gLiteMode) ZUSProbeMergeDoors();
            if (!gLiteMode) ZUSInstallRewrite();
            if (!gLiteMode) ZUSVoiceInstall();
            if (!gLiteMode) ZUSAnonInstall();
            if (!gLiteMode) ZUSAIRInstall();
            if (!gLiteMode) ZUSInstallListBlur();
            if (!gLiteMode) ZUSInstallListMenu();
            if (!gLiteMode) ZUSInstallListSheetProbe();
            if (!gLiteMode) ZUSInstallListInboxAppear();
            if (!gLiteMode) ZUSInstallCountdownObserver();
            ZUSUpdatePresentFromCache();
            ZUSUpdateCheck(NO);
            });
        });
    }
}
