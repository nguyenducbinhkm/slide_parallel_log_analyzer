# Kịch bản thuyết trình – Phần 1: Xử lý tuần tự

> Thời lượng dự kiến: **8–10 phút** cho 12 slide.
> Phần chữ thường là lời nói; phần *[trong ngoặc vuông, in nghiêng]* là gợi ý hành động (chỉ vào đâu, dừng ở đâu).
> Không cần học thuộc từng chữ. Nắm ý chính của mỗi đoạn rồi nói theo cách của mình.

---

## Slide mở phần – "01 · PHẦN 1 – Xử lý tuần tự" (~15 giây)

Phần đầu tiên em trình bày phiên bản **tuần tự** của chương trình. Đây là phần nền: cùng một logic xử lý này sẽ được dùng lại nguyên vẹn khi chạy song song ở phần sau. Nên nếu phần này rõ ràng, phần song song sẽ dễ hiểu hơn rất nhiều.

Phần này có ba ý: bài toán và dữ liệu đầu vào, thuật toán xử lý, và cách chương trình tự đảm bảo kết quả đúng.

---

## 1. Bài toán: từ hàng triệu dòng log đến con số có ý nghĩa (~50 giây)

Hãy hình dung một hệ thống đang chạy, mỗi giây nó ghi ra hàng trăm dòng log. Sau một ngày, ta có một file hơn **một trăm megabyte**, cỡ **một triệu dòng**. Mở file ra đọc bằng mắt thì không ai trả lời được những câu như: hôm nay có bao nhiêu lỗi nghiêm trọng, mã lỗi nào xuất hiện nhiều nhất, người dùng nào hoạt động nhiều nhất, hay vào phút nào hệ thống bận nhất.

*[Chỉ vào khối bên phải]* Đó chính là những câu hỏi chương trình của nhóm trả lời. Đầu vào là một file log văn bản; đầu ra là các bảng thống kê dạng CSV và một file JSON tổng hợp.

*[Chỉ vào dòng thứ tư bên trái, dòng có tháng 13]* Một điểm cần lưu ý: log thật không phải lúc nào cũng sạch. Có dòng ghi sai, như dòng này có tháng 13. Chương trình không được dừng lại hay bỏ qua lặng lẽ, mà phải **nhận diện và báo** được dòng sai.

Mục tiêu của đề tài có hai tầng: trước hết phải thống kê **đúng**, sau đó mới làm cho nó **nhanh** bằng nhiều luồng.

---

## 2. Một dòng log gồm những gì? (~45 giây)

Để thống kê được, trước hết phải thống nhất một dòng log trông như thế nào.

*[Chỉ dọc theo dòng log được tô màu, từ trái sang phải]* Mỗi dòng có ba phần **bắt buộc**, nằm đúng thứ tự: thời điểm xảy ra sự kiện, mức độ, và mã sự kiện. Sau đó có thể có thêm ba phần **tùy chọn**: người dùng, phiên làm việc, và một đoạn mô tả.

Nhóm chọn định dạng chặt về thứ tự để việc kiểm tra nhanh và rõ ràng: chương trình chỉ cần đọc từ trái sang phải, không phải đoán trường nào là trường nào.

Có hai chi tiết đáng nói. Thứ nhất, phần mô tả **không** dùng để thống kê, vì nó là văn bản tự do. Thứ hai, *[chỉ card "Cả dòng"]* dòng rỗng được đếm riêng là dòng trống chứ không phải lỗi, và chương trình đọc được cả file kiểu Windows lẫn kiểu Linux.

---

## 3. Kiểm tra một dòng: dừng ở lỗi đầu tiên (~50 giây)

Vậy làm sao biết một dòng là hợp lệ hay sai?

*[Đưa tay theo chuỗi ô từ trái sang phải]* Chương trình kiểm tra lần lượt từng bước theo đúng thứ tự trường trong dòng. Đầu tiên là kiểm tra cả dòng: có quá dài không, có bắt đầu bằng khoảng trắng không. Sau đó đến thời điểm, mức độ, mã, rồi đến các trường tùy chọn.

Nguyên tắc quan trọng là: **sai ở bước nào thì dừng ngay ở bước đó** và gán đúng một mã lỗi. Như vậy mỗi dòng lỗi có đúng một lý do, nên khi cộng lại, tổng số theo từng loại lỗi luôn bằng tổng số dòng lỗi. Điều này sẽ quan trọng ở slide kiểm tra tính nhất quán.

*[Chỉ vào bảng ví dụ]* Ví dụ dòng thứ hai: định dạng thời gian đúng mẫu, nhưng tháng 13 không tồn tại, nên rơi vào lỗi E02. Dòng thứ ba viết mức độ bằng chữ thường, nên là E04. Có tổng cộng 11 loại lỗi như vậy.

---

## 4. Luồng xử lý tổng quát (~40 giây)

Giờ nhìn toàn cảnh chương trình chạy thế nào.

*[Chỉ lần lượt các ô]* Chương trình nhận tham số, đọc file vào bộ nhớ, rồi đi qua từng dòng: kiểm tra, và nếu hợp lệ thì cập nhật thống kê. Đọc xong thì kiểm tra lại tính nhất quán, tính top-k, tổng hợp theo thời gian, và ghi kết quả.

*[Chỉ vào ngoặc nhọn ở giữa]* Phần cần chú ý nhất là ba ô ở giữa. Đó là **vòng lặp qua từng dòng**, và nó chiếm khoảng **85% thời gian chạy**. Đây chính là phần mà sau này nhóm đem đi song song hóa; các phần còn lại khá nhẹ.

Ngoài ra, mỗi giai đoạn đều được đo thời gian riêng và lưu vào kết quả. Nhờ vậy ở phần so sánh, nhóm biết chính xác thời gian tăng hay giảm ở giai đoạn nào, chứ không chỉ có một con số tổng.

---

## 5. Thuật toán tuần tự (mã giả) (~40 giây)

*[Không đọc từng dòng mã giả, chỉ nói ý]* Thuật toán khá thẳng: đọc file, tạo một bộ thống kê rỗng, đi qua mọi dòng một lần, rồi tổng hợp và ghi ra.

*[Chỉ card "Độ phức tạp"]* Về độ phức tạp: mỗi dòng chỉ được xử lý đúng một lần, và mỗi lần cập nhật bảng đếm tốn thời gian gần như hằng số, nên tổng thời gian **tỉ lệ tuyến tính với số dòng**. Bước top-k không sắp xếp toàn bộ, mà chỉ chọn ra k phần tử lớn nhất, nên rất rẻ.

*[Chỉ hộp màu cam]* Điều em muốn nhấn mạnh là bước 3, vòng lặp qua các dòng, được viết thành **một hàm riêng**, nhận vào một đoạn dữ liệu. Bản tuần tự gọi nó một lần cho cả file. Bản song song sẽ gọi đúng hàm đó cho từng phần nhỏ của file. Nhờ vậy hai bản dùng chung một logic, và việc so sánh kết quả giữa hai bản là công bằng.

---

## 6. Đọc file: một vùng nhớ liên tục (~40 giây)

Một quyết định thiết kế quan trọng là cách đọc file.

*[Chỉ vào hình dải byte]* Chương trình đọc **toàn bộ file một lần** vào một vùng nhớ liên tục. Nếu đầu file có ký hiệu BOM thì đánh dấu điểm bắt đầu dữ liệu ngay sau nó. Từ đó trở đi, chương trình không sao chép dữ liệu nữa; mọi bước chỉ "nhìn" vào vùng nhớ này.

*[Chỉ ba ô số liệu]* Với file 106 MB, bước đọc mất khoảng 100 mili-giây.

Tất nhiên có đánh đổi: file phải vừa với RAM. Đổi lại, lợi ích rất lớn cho phần song song: nhiều luồng có thể **cùng đọc** một vùng nhớ mà không cần chia nhỏ file hay chép ra nhiều bản.

---

## 7. Bên trong vòng lặp: mỗi dòng đi một trong ba nhánh (~40 giây)

Đi sâu vào vòng lặp chính.

*[Đưa tay theo mũi tên]* Chương trình lấy từng dòng. Nếu là dòng trống thì chỉ tăng bộ đếm dòng trống rồi đi tiếp. Nếu có nội dung thì đem đi kiểm tra như slide trước. Từ đây có hai kết cục: **hợp lệ** thì cộng vào các bảng thống kê; **lỗi** thì cộng vào bộ đếm của mã lỗi tương ứng và ghi lại vị trí dòng đó trong file.

Về phần ghi vị trí: chương trình không lưu hết mọi dòng lỗi, mà chỉ giữ một số dòng lỗi **đầu tiên** để báo lại cho người dùng. Như vậy dù file có hàng chục nghìn dòng lỗi thì bộ nhớ cũng không phình ra.

Ở chế độ tuần tự, toàn bộ vòng lặp này chạy trên một luồng, với một bộ thống kê duy nhất.

---

## 8. Một sự kiện hợp lệ được đếm vào đâu? (~45 giây)

*[Chỉ khối sự kiện bên trái]* Lấy một sự kiện cụ thể: một dòng ERROR, mã E500, của người dùng bob, phiên s02.

*[Đưa tay qua các mũi tên]* Chỉ một sự kiện này đã làm tăng **sáu** bộ đếm khác nhau: theo mức độ, theo mã, theo người dùng, theo phiên, theo cửa sổ một phút mà nó rơi vào, và cập nhật khoảng thời gian sớm nhất, muộn nhất của file.

Đây là slide quan trọng nhất của phần tuần tự, vì nó cho thấy một tính chất then chốt: **mọi bộ đếm đều là phép cộng**. Nếu ta chia file làm bốn phần, đếm riêng từng phần rồi cộng lại, kết quả vẫn y hệt như đếm cả file một lần.

Tính chất này chính là lý do bài toán **song song hóa được**. Đây là cầu nối sang phần của bạn em.

---

## 9. Tự kiểm tra trước khi xuất: các bất biến (~45 giây)

Làm sao biết chương trình đếm đúng, nhất là khi số dòng lên tới cả triệu?

Nhóm cài sẵn một số **đẳng thức luôn phải đúng** và cho chương trình tự kiểm tra trước khi ghi kết quả. *[Chỉ vào cây số liệu]* Đây là số thật của file một triệu dòng: một triệu dòng thì không có dòng trống, nên cả một triệu dòng đều có nội dung. Trong đó 990.099 dòng hợp lệ cộng 9.901 dòng lỗi, đúng bằng một triệu. Rồi tổng theo mức độ, tổng theo mã, tổng theo cửa sổ thời gian, tất cả đều phải bằng đúng 990.099.

Nếu có một đẳng thức sai, chương trình **dừng và báo lỗi nội bộ** chứ không xuất số liệu sai ra ngoài.

Các bất biến này còn có giá trị thêm ở phần song song: khi chia việc cho nhiều luồng, chỉ cần một dòng bị đếm hai lần hoặc bị bỏ sót là các đẳng thức này sẽ sai ngay. Vì vậy chúng đóng vai trò lưới an toàn.

---

## 10. Kết quả trên file 1 triệu dòng (~35 giây)

*[Chỉ biểu đồ]* Đây là kết quả thật khi chạy trên file một triệu dòng. Phần lớn sự kiện là INFO, khoảng 594 nghìn; ERROR và WARN mỗi loại khoảng 150–170 nghìn; FATAL ít nhất.

*[Chỉ bảng top code]* Bên phải là năm mã xuất hiện nhiều nhất. Các con số khá sát nhau, và em xin nói rõ lý do: đây là **dữ liệu tổng hợp** do nhóm tự sinh bằng công cụ có seed cố định, các mã được phân bố đều. Với log thật, phân bố sẽ lệch hơn nhiều.

Toàn bộ kết quả được ghi ra 9 file CSV và một file JSON. File JSON chứa cả số liệu lẫn thời gian từng giai đoạn, và chính file này được dùng cho phần so sánh hiệu năng.

---

## 11. Kiểm thử và chuyển tiếp (~30 giây)

Ngoài kiểm tra bất biến lúc chạy, nhóm còn viết bộ kiểm thử riêng cho các trường hợp dễ sai: file rỗng, file chỉ có dòng trống, dòng cuối không có ký tự xuống dòng, đủ 11 loại lỗi, file kiểu Windows, file có BOM. Hiện toàn bộ **105 bài kiểm thử đơn vị** và **2 bài kiểm thử chạy chương trình** đều đạt.

Tóm lại phần tuần tự: chương trình đọc file một lần, đi qua mỗi dòng một lần, và mọi thống kê đều là phép cộng, nên có thể chia ra rồi cộng lại. Kết quả của bản tuần tự được dùng làm **chuẩn** để đối chiếu.

Phần tiếp theo, bạn em sẽ trình bày cách chia chính công việc này cho nhiều luồng bằng OpenMP, và vì sao kết quả vẫn khớp hoàn toàn với bản tuần tự.

*[Nhường lời]*

---

## Câu hỏi có thể gặp và gợi ý trả lời

**Hỏi: Vì sao đọc cả file vào RAM mà không đọc từng dòng?**
Đọc một lần rồi xử lý trên bộ nhớ nhanh hơn nhiều so với gọi đọc file cho từng dòng. Quan trọng hơn, khi song song thì nhiều luồng cùng đọc chung một vùng nhớ mà không cần khóa. Nhược điểm là file phải vừa RAM. Với file lớn hơn RAM, hướng giải quyết là đọc theo khối hoặc ánh xạ file vào bộ nhớ.

**Hỏi: Vì sao mỗi dòng lỗi chỉ có một mã lỗi?**
Vì chương trình dừng ở bước kiểm tra đầu tiên bị sai. Nhờ đó tổng các mã lỗi luôn bằng số dòng lỗi, nên kiểm tra được bằng bất biến. Nếu một dòng mang nhiều mã thì phép cộng đó không còn đúng.

**Hỏi: Dòng trống có bị tính là lỗi không?**
Không. Dòng rỗng hoặc chỉ có khoảng trắng được đếm riêng là dòng trống. Còn dòng có nội dung nhưng **bắt đầu** bằng khoảng trắng thì là lỗi E11.

**Hỏi: Top-k tính thế nào, nếu hai mã bằng số lần thì sao?**
Chương trình chỉ chọn k phần tử lớn nhất chứ không sắp xếp toàn bộ. Khi bằng số lần thì xếp theo khóa tăng dần, nên kết quả luôn cố định giữa các lần chạy.

**Hỏi: Cửa sổ thời gian được tính ra sao?**
Lấy thời điểm của sự kiện chia cho độ dài cửa sổ (mặc định 1 phút) và làm tròn xuống, ra số thứ tự cửa sổ. Mọi sự kiện cùng số thứ tự thì thuộc cùng một cửa sổ, với khoảng `[bắt đầu, kết thúc)`.

**Hỏi: Dữ liệu là log thật hay tự tạo?**
Là dữ liệu tổng hợp, sinh bằng công cụ `loggen` của nhóm với seed cố định, nên chạy lại vẫn ra đúng file đó. File có chủ đích chứa khoảng 1% dòng lỗi để kiểm tra phần nhận diện lỗi. Nhóm không dùng log thật vì vấn đề dữ liệu riêng tư.

**Hỏi: Độ phức tạp của chương trình là bao nhiêu?**
Thời gian tuyến tính theo số dòng, vì mỗi dòng xử lý một lần và cập nhật bảng băm trung bình tốn thời gian hằng số. Bộ nhớ gồm kích thước file cộng số khóa khác nhau cần đếm.
