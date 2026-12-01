#import "template.typ": chuyen-de-doc, cd-table

#show: chuyen-de-doc.with(
  so-chuyen-de: 2,
  ten-chuyen-de: "Phân tích và thiết kế kiến trúc hệ thống CAMS (quản lý tập trung, tự động hóa cấu hình và giám sát an ninh mạng)",
  chu-tri: "Nguyễn Quốc Việt",
  nhom-thuc-hien: "Nguyễn Quốc Việt, Nguyễn Phan Kiên, Nguyễn Trần Đạt Phú",
  huong-dan: "ThS. Phan Thanh Toản",
  thoi-gian: "TP. Hồ Chí Minh, tháng 12 năm 2026",
  has-figures: true,
  has-tables: true,
  bib-file: "references.bib",
)

== Mô hình hệ thống

#figure(
  image("figures/22_architecture_overview.svg", width: 76%),
  caption: [Kiến trúc phân lớp của hệ thống CAMS],
) <fig-layer-architecture>

@fig-layer-architecture trình bày mô hình kiến trúc tổng thể của hệ thống Centralized Automation and Monitoring System (CAMS), được thiết kế dưới dạng phần mềm máy tính để bàn vận hành cục bộ nhằm quản lý tập trung, tự động hóa cấu hình và giám sát an ninh mạng cho thiết bị Cisco IOS. Tác nhân sử dụng trực tiếp CAMS là người quản trị mạng, giảng viên hoặc sinh viên vận hành phòng thực hành. Người sử dụng khởi tạo không gian làm việc, khai báo danh mục thiết bị, đồng bộ cấu hình đang chạy, chuẩn bị cấu hình mong muốn trên biểu mẫu, kiểm duyệt khối lệnh trước khi triển khai và theo dõi kết quả thực thi cũng như sự kiện giám sát. Ở phía ngoài, CAMS tương tác với các bộ định tuyến và bộ chuyển mạch Cisco IOS qua giao thức quản trị từ xa SSH hoặc Telnet @rfc4251 @ciscoIosCommandRef, tiếp nhận bản tin Syslog do thiết bị gửi về @rfc5424, đồng thời kết nối tới các dịch vụ hỗ trợ gồm máy chủ SFTP để trao đổi tệp, máy chủ SMTP và Telegram Bot API để chuyển tiếp cảnh báo.

Để liên kết chặt chẽ giữa thiết kế phần mềm và mục tiêu của đề tài, yêu cầu chức năng của CAMS được phân thành bốn nhóm tương ứng với ba trụ cột quản lý tập trung, tự động hóa cấu hình và giám sát, phản ứng an ninh mạng như tổng hợp tại @tab-functional-req. Trong đó, máy khách SFTP, đầu cuối nhúng và chức năng đóng gói dự án đóng vai trò tiện ích hỗ trợ vận hành; còn chức năng thu nhận và khai thác Syslog thuộc nhóm giám sát chính vì trực tiếp cung cấp dữ liệu đầu vào cho cảnh báo và phản ứng sự kiện.

#cd-table(
  columns: (18%, 49%, 33%),
  header: ([Nhóm], [Yêu cầu chức năng], [Dữ liệu hoặc đầu ra]),
  rows: (
    ([Quản lý], [Thêm, sửa, xóa và nhập danh mục thiết bị; quản lý phiên kết nối; đồng bộ và lưu lịch sử `running-config`.], [Danh mục thiết bị, trạng thái kết nối, bản sao lịch sử cấu hình.]),
    ([Tự động hóa], [Kiểm tra tham số đầu vào; sinh lệnh theo mẫu cho từng nghiệp vụ Lớp 2, Lớp 3; xem trước, triển khai và ghi nhận kết quả theo từng thiết bị.], [Cấu hình chờ áp dụng, khối lệnh xem trước, phản hồi thực thi CLI.]),
    ([Giám sát], [Thu thập trạng thái vận hành; tiếp nhận, lưu trữ, lọc và xuất bản tin Syslog; gửi cảnh báo qua Email và Telegram.], [Trạng thái quan sát, nhật ký kèm nguồn và mốc thời gian, trạng thái gửi cảnh báo.]),
    ([Bảo mật], [Triển khai chính sách bảo vệ trên thiết bị; chuẩn hóa sự kiện an ninh; đánh giá quy tắc tự động hóa và thực thi phản ứng có kiểm soát.], [Chính sách đã áp dụng, sự kiện an ninh chuẩn hóa, hành động phản ứng và kết quả xác minh.]),
  ),
  caption: [Yêu cầu chức năng của hệ thống CAMS theo phạm vi đề tài],
) <tab-functional-req>

Bên cạnh các yêu cầu chức năng tại @tab-functional-req, mô hình hệ thống được ràng buộc bởi sáu yêu cầu phi chức năng làm cơ sở cho quyết định kiến trúc: (1) *khả năng phản hồi*, yêu cầu các tác vụ mạng chạy trên luồng nền để giao diện không bị treo trong thời gian chờ thiết bị @pythonThreadingDocs; (2) *nhất quán dữ liệu*, kiểm tra hợp lệ tham số trước khi lưu và phân biệt rạch ròi giữa cấu hình chờ áp dụng, cấu hình đã đồng bộ và dữ liệu quan sát mới thu thập; (3) *kiểm soát thực thi*, tuần tự hóa các thao tác trên cùng một phiên thiết bị, quản lý thời gian chờ và báo lỗi tách bạch theo từng thiết bị; (4) *bảo vệ dữ liệu*, hạn chế lộ thông tin xác thực trong nhật ký và bản xem trước, đồng thời mã hóa thông tin nhạy cảm khi lưu trữ; (5) *khả năng truy vết*, lưu lịch sử cấu hình cùng nguồn gửi, mốc thời gian và nội dung gốc của bản tin nhật ký; và (6) *khả năng bảo trì*, tách rời trách nhiệm giữa giao diện, nghiệp vụ, lưu trữ và giao tiếp mạng để thuận lợi cho kiểm thử từng thành phần.

Để đáp ứng đồng thời các yêu cầu trên, CAMS áp dụng mô hình kiến trúc phân lớp gồm bốn lớp chính như minh họa tại @fig-layer-architecture:
- *Lớp giao diện (Qt Quick/QML)* @qtQuickDocs: đảm nhận việc tiếp nhận thao tác từ người quản trị qua các biểu mẫu nghiệp vụ và hiển thị danh mục thiết bị, bản xem trước lệnh, nhật ký Syslog cũng như trạng thái thực thi. Lớp này không trực tiếp mở kết nối mạng hay truy vấn cơ sở dữ liệu.
- *Lớp cầu nối điều phối (PyQt6)* @pyqt6Docs: đóng vai trò trung gian tiếp nhận yêu cầu từ giao diện khai báo QML, gọi dịch vụ nghiệp vụ tương ứng và phát tín hiệu cập nhật kết quả bất đồng bộ về giao diện.
- *Lớp nghiệp vụ và dữ liệu*: thực hiện kiểm tra định dạng và ràng buộc phụ thuộc tham số, quản lý trạng thái cấu hình mong muốn so với trạng thái quan sát trên hai cơ sở dữ liệu SQLite tách biệt @sqliteDocs, đồng thời quản lý lịch sử cấu hình trong kho Git cục bộ thông qua thư viện Dulwich @dulwichDocs.
- *Lớp mạng và thực thi*: quản lý phiên kết nối SSH/Telnet tới thiết bị Cisco IOS thông qua Netmiko và Paramiko @netmikoDocs @paramikoDocs, kết hợp bộ tạo mẫu Jinja2 @jinja2Docs để biên dịch dữ liệu cấu hình thành chuỗi lệnh CLI và thực thi trên các tác vụ nền.

Ngoài bốn lớp chính, ba thành phần có vòng đời vận hành liên tục hoặc tương tác trực tiếp gồm bộ thu nhận Syslog, Automation Engine (Go core) và đầu cuối nhúng được tổ chức độc lập với luồng giao diện. Bộ thu Syslog lắng nghe và chuẩn hóa nhật ký từ thiết bị, Automation Engine (Go core) đánh giá sự kiện theo bộ quy tắc phản ứng, còn đầu cuối nhúng phục vụ thao tác dòng lệnh trực tiếp khi cần xác minh hoặc xử lý ngoại lệ. Việc tách riêng các thành phần này giúp tác vụ nền kéo dài không ảnh hưởng tới độ phản hồi của giao diện, đồng thời tạo ranh giới rõ ràng để triển khai và kiểm thử từng cơ chế vận hành ở mục tiếp theo.

== Thiết kế các luồng vận hành, cơ chế bảo mật và dữ liệu

Trên nền tảng kiến trúc phân lớp trình bày tại Mục I, hệ thống CAMS triển khai bốn thiết kế cốt lõi gồm: luồng quản lý tập trung và tự động hóa cấu hình, luồng giám sát Syslog kết hợp vòng phản ứng tự động, cơ chế kiểm soát phân quyền và bảo mật dữ liệu, cùng mô hình cơ sở dữ liệu phân tách trạng thái.

*Luồng quản lý tập trung và tự động hóa cấu hình* được xây dựng theo quy trình ba giai đoạn liên hoàn. Ở giai đoạn đồng bộ trạng thái cơ sở, người quản trị chọn thiết bị trong danh mục để bộ quản lý phiên thiết lập kết nối SSH hoặc Telnet @rfc4251 @rfc4253; tác vụ nền thu thập `running-config`, lưu bản sao vào kho Git cục bộ thông qua Dulwich @dulwichDocs và phân tích các phần cấu hình được hỗ trợ để cập nhật cơ sở dữ liệu. Nếu quá trình kết nối hoặc phân tích thất bại, giao diện thông báo rõ ràng nhằm tránh nhầm lẫn giữa dữ liệu cũ và trạng thái vừa thu thập. Ở giai đoạn chuẩn bị cấu hình mong muốn, người quản trị nhập tham số trên biểu mẫu cho từng nghiệp vụ (như cổng mạng, DHCP, OSPF, HSRP, ACL, NAT/PAT hoặc chuyển mạch Lớp 2); sau khi kiểm tra định dạng và quan hệ phụ thuộc, ứng dụng ghi thay đổi ở trạng thái chờ mà chưa gửi lệnh xuống thiết bị, đồng thời phân biệt bản ghi chờ thêm/sửa với bản ghi chờ xóa.

Ở giai đoạn xem trước và thực thi (*View & Push*), như thể hiện tại @fig-state-flow, CAMS đọc dữ liệu ở trạng thái chờ và sử dụng bộ tạo mẫu Jinja2 @jinja2Docs để sinh khối lệnh tương ứng cho từng thiết bị đích. Người quản trị rà soát danh sách thiết bị, nội dung thay đổi và thứ tự lệnh trước khi xác nhận triển khai.

#figure(
  image("figures/02_state_flow.svg", width: 100%),
  caption: [Luồng cấu hình từ dữ liệu chờ đến thực thi và cập nhật kết quả],
) <fig-state-flow>

Trình tự trao đổi giữa các thành phần trong quy trình *View & Push* được minh họa tại @fig-view-push-sequence. Sau khi người quản trị xác nhận bản xem trước, tác vụ nền gửi lệnh qua phiên Netmiko/Paramiko @netmikoDocs @paramikoDocs, thu nhận phản hồi và ghi nhận kết quả tách bạch theo từng thiết bị để một lỗi cục bộ không che khuất trạng thái của các thiết bị khác. Các thao tác hướng tới cùng một thiết bị được tuần tự hóa nhằm tránh xung đột phiên; tuy nhiên, vì một khối lệnh CLI vẫn có thể chỉ được áp dụng một phần và không mặc nhiên có khả năng hoàn tác tự động, việc xác minh dịch vụ bằng lệnh kiểm tra hoặc lưu lượng thử vẫn là bước cần thiết.

#figure(
  image("figures/24_view_push_sequence.svg", width: 100%),
  caption: [Sơ đồ tuần tự của quy trình View & Push],
) <fig-view-push-sequence>

*Luồng giám sát tập trung và vòng phản ứng an ninh tự động* kết hợp hai nhánh thu thập dữ liệu: truy vấn trạng thái chủ động theo lệnh và tiếp nhận bản tin Syslog thụ động do thiết bị Cisco IOS gửi về qua UDP @rfc3164 @rfc5424 @rfc5426 @ciscoSyslogGuide. Mỗi bản tin Syslog được lưu kèm địa chỉ nguồn, mốc thời gian nhận, mức độ nghiêm trọng, mã sự kiện (khi phân tích được) và nội dung gốc, đáp ứng nguyên tắc lưu vết của NIST SP 800-92 @nistSp80092. Hệ thống phân biệt nhóm nguồn theo chuẩn Syslog với mã phân hệ của Cisco IOS để tránh sai lệch khi lọc, đồng thời phân biệt dấu thời gian thiết bị ghi với thời điểm CAMS tiếp nhận trong trường hợp đồng hồ thiết bị chưa đồng bộ. Quá trình thu nhận, lưu trữ, lọc và chuyển tiếp cảnh báo qua Email/Telegram được thể hiện tại @fig-syslog-sequence.

#figure(
  image("figures/review-syslog-sequence.svg", width: 100%),
  caption: [Sơ đồ tuần tự thu nhận, lưu trữ và khai thác Syslog],
) <fig-syslog-sequence>

Để liên kết giám sát với xử lý sự cố an ninh có kiểm soát, các bản tin Syslog phù hợp được chuẩn hóa thành sự kiện an ninh và chuyển sang Automation Engine (Go core). Như minh họa tại @fig-automation-go-sequence, kiến trúc tách rõ ba ranh giới trách nhiệm: nhận biết và chuẩn hóa sự kiện, đánh giá quy tắc quyết định phản ứng, và thực thi lệnh trên thiết bị qua executor SSH. Mỗi quy tắc quy định loại sự kiện mục tiêu, phạm vi thiết bị, điều kiện đi kèm, hành động phản ứng và cơ chế kiểm soát tần suất nhằm ngăn một sự kiện lặp liên tục kích hoạt nhiều hành động dư thừa. Khi sự kiện thỏa mãn điều kiện, Automation Engine sinh kế hoạch phản ứng, chuyển cho executor SSH áp dụng lên thiết bị, thực hiện bước xác minh và lưu lại kết quả để phục vụ đối chiếu.

#figure(
  image("figures/automation-go-core-sequence.svg", width: 100%),
  caption: [Sơ đồ tuần tự từ sự kiện Syslog đến hành động phản ứng đã được xác minh],
) <fig-automation-go-sequence>

*Cơ chế phân quyền thực thi và bảo mật dữ liệu* trong CAMS bao phủ hai lớp bảo vệ có phạm vi khác nhau: quyền thực thi trên thiết bị mạng và an toàn dữ liệu lưu trữ cục bộ. Trên thiết bị Cisco IOS, CAMS sử dụng mức đặc quyền 15 cho các luồng cấu hình hiện có; trước khi gửi khối lệnh, hệ thống nhận biết chế độ làm việc, kiểm tra mức quyền và thực hiện nâng quyền khi có thông tin xác thực hợp lệ, đồng thời dừng thao tác và báo lỗi nếu không xác nhận được quyền cần thiết. Đối với dữ liệu lưu trữ cục bộ, để hạn chế nguy cơ dò mật khẩu và sửa đổi trái phép tệp dự án, CAMS kết hợp hàm dẫn xuất khóa Argon2id theo RFC 9106 @rfc9106 với chế độ mã hóa có xác thực AES-256-GCM theo NIST SP 800-38D @nistSp80038d @cryptographyKdfDocs @cryptographyAeadDocs. Khi dự án đặt mật khẩu, khóa bảo vệ được dẫn xuất từ mật khẩu người dùng và gắn ngữ cảnh sử dụng để ngăn sao chép bản mã sang thiết bị hoặc trường khác; nếu mật khẩu sai hoặc bản mã bị chỉnh sửa, bước xác thực sẽ từ chối dữ liệu. Trường hợp dự án không đặt mật khẩu, khóa sinh từ dữ liệu cục bộ chỉ cung cấp mức bảo vệ hạn chế hơn, và thông tin rõ vẫn tồn tại tạm thời trong bộ nhớ khi mở phiên kết nối. Các cơ chế bảo vệ chính được tổng hợp tại @tab-security-architecture.

#cd-table(
  columns: (22%, 34%, 44%),
  header: ([Tính năng], [Công nghệ và thuật toán], [Cơ chế hoạt động]),
  rows: (
    ([Kiểm tra đặc quyền], [Cơ chế xác thực và nâng quyền Cisco IOS], [Kiểm tra mức đặc quyền 15 trước khi triển khai cấu hình, nâng quyền khi cần và dừng kèm thông báo lỗi nếu không đáp ứng.]),
    ([Mã hóa dữ liệu lưu trữ], [Argon2id (RFC 9106) và AES-256-GCM (NIST SP 800-38D)], [Dẫn xuất khóa từ mật khẩu dự án, mã hóa có xác thực các trường nhạy cảm và gói dự án, phát hiện sửa đổi trái phép.]),
    ([Ghi nhật ký ACL], [Mẫu cấu hình và cơ chế logging Cisco IOS], [Sinh tùy chọn ghi nhật ký cho quy tắc ACL được hỗ trợ khi thiết bị đã khai báo đích Syslog và ngưỡng gửi phù hợp.]),
  ),
  caption: [Tham chiếu kiến trúc an ninh, phân quyền và giám sát của hệ thống CAMS],
) <tab-security-architecture>

*Thiết kế cơ sở dữ liệu phân tách trạng thái* là nền tảng để CAMS duy trì tính nhất quán giữa cấu hình mong muốn và dữ liệu thu thập @elmasri2016database @sqliteDocs. Thay vì gộp chung trong một tệp, CAMS tổ chức hai cơ sở dữ liệu SQLite riêng biệt: tệp `device_network.db` lưu danh mục thiết bị và cấu hình mong muốn (cổng mạng, DHCP, định tuyến, ACL, NAT, chuyển mạch và đích Syslog), còn tệp `info_collected.db` lưu dữ liệu quan sát thu thập từ thiết bị (bảng định tuyến, bảng liên kết DHCP, thống kê ACL, phiên NAT và bản tin Syslog đã nhận). Đối chiếu các khai báo `CREATE TABLE` trong lược đồ nguồn hiện tại ghi nhận 74 bảng trong nhóm `device_network` và 19 bảng trong nhóm `info_collected` (tổng cộng 93 tên bảng trong mã nguồn lược đồ). Các thực thể đại diện cùng khóa chính và khóa ngoại được trình bày tại @tab-core-erd.

#cd-table(
  columns: (31%, 31%, 38%),
  header: ([Bảng], [Khóa chính / khóa ngoại], [Vai trò]),
  rows: (
    ([`t01_devices`], [PK: `host`], [Danh mục và thông tin kết nối thiết bị.]),
    ([`t02_interface_name`], [PK: `iface_id`; FK: `host`], [Cổng mạng và trạng thái cấu hình.]),
    ([`t04_ospf_processes`], [PK: `ospf_id`; FK: `host`], [Tiến trình OSPF và Router ID.]),
    ([`t04_ospf_networks`], [PK: `id`; FK: `ospf_id`], [Mạng, wildcard mask và vùng OSPF.]),
    ([`t05_ACL_DB`], [PK: `Acl_id`; FK: `host`], [Tên, loại ACL và trạng thái cấu hình.]),
    ([`t05_extended_acl_rules`], [PK: `id`; FK: `acl_id`], [Thứ tự, hành động và điều kiện khớp luật ACL.]),
    ([`t05_router_iface_acl`], [PK: `id`; FK: `iface_id`, `acl_id`], [Gắn ACL vào cổng mạng theo chiều vào hoặc ra.]),
    ([`t05_NAT_DB`], [PK: `nat_id`; FK: `host`], [Cấu hình NAT và loại chuyển đổi địa chỉ.]),
    ([`t10_syslog_servers`], [PK ghép: `device_host`, `server_ip`, `protocol`, `port`; FK: `device_host`], [Đích Syslog và trạng thái triển khai theo thiết bị.]),
  ),
  caption: [Các bảng và khóa đại diện trong lược đồ dữ liệu của CAMS],
) <tab-core-erd>

@fig-core-erd mô tả quan hệ khóa ngoại đại diện đã khai báo trong `device_network.db`, trong đó mũi tên hướng từ bảng cha được tham chiếu tới bảng con chứa khóa ngoại. Phần lớn liên kết có bản số một-nhiều; riêng quan hệ từ `t02_interface_name` tới `t02_router_iface_l3` là một-tối-đa-một vì mỗi cổng mạng chỉ có tối đa một bản ghi cấu hình Lớp 3. Bảng `t05_router_iface_acl` tham chiếu đồng thời cổng mạng và ACL, còn `t10_syslog_servers` liên kết tới thiết bị qua `device_host`. Riêng bảng `t12_syslog_messages` nằm trong `info_collected.db`, trong đó trường `device_host` chỉ dùng để đối chiếu logic theo thiết bị chứ không khai báo khóa ngoại liên cơ sở dữ liệu.

#figure(
  image("figures/review-core-erd.svg", width: 100%),
  caption: [Lược đồ khóa ngoại đại diện trong cơ sở dữ liệu `device_network.db`],
) <fig-core-erd>

Tổng hợp lại, thiết kế của CAMS gắn kết đồng bộ kiến trúc bốn lớp, quy trình tự động hóa cấu hình có kiểm duyệt *View & Push*, luồng giám sát Syslog nối liền Automation Engine (Go core), cơ chế bảo vệ dữ liệu Argon2id/AES-256-GCM và mô hình hai cơ sở dữ liệu SQLite phân tách trạng thái. Kiến trúc và các sơ đồ thiết kế trình bày trong chuyên đề này là cơ sở trực tiếp để hiện thực ứng dụng và tổ chức kiểm chứng thực nghiệm trên mô hình mạng nhiều bộ định tuyến, bộ chuyển mạch trong giai đoạn tiếp theo của đề tài.


