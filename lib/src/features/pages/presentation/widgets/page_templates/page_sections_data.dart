class PageSectionData {
  const PageSectionData({required this.title, required this.lines});
  final String title;
  final List<String> lines;
}

const privacyPageSections = <PageSectionData>[
  PageSectionData(
    title: 'Thu thập dữ liệu',
    lines: [
      'Thu thập thông tin cần thiết để xử lý đơn hàng và chăm sóc khách hàng.',
      'Dữ liệu truy cập và cookie được dùng để cải thiện trải nghiệm.',
    ],
  ),
  PageSectionData(
    title: 'Sử dụng và chia sẻ',
    lines: [
      'Chỉ chia sẻ dữ liệu cần thiết cho đơn vị vận chuyển/thanh toán.',
      'Không bán hoặc trao đổi dữ liệu cá nhân vì mục đích thương mại.',
    ],
  ),
  PageSectionData(
    title: 'Quyền của khách hàng',
    lines: [
      'Có quyền yêu cầu xem, chỉnh sửa hoặc xóa dữ liệu cá nhân.',
      'Có thể từ chối nhận thông tin tiếp thị bất cứ lúc nào.',
    ],
  ),
];

const shippingPageSections = <PageSectionData>[
  PageSectionData(
    title: 'Thời gian giao hàng',
    lines: [
      'Đơn trước 14:00 có thể giao trong ngày ở khu vực nội thành.',
      'Lễ/Tết và cuối tuần có thể chậm hơn do lưu lượng đơn tăng cao.',
    ],
  ),
  PageSectionData(
    title: 'Quy trình đóng gói',
    lines: [
      'Sản phẩm được đóng gói cẩn thận để hạn chế hư hỏng khi vận chuyển.',
      'Sản phẩm cần lạnh được bảo quản phù hợp trong quá trình giao nhận.',
    ],
  ),
];

const returnPageSections = <PageSectionData>[
  PageSectionData(
    title: 'Trường hợp được đổi trả',
    lines: [
      'Sản phẩm lỗi, sai đơn hoặc hư hỏng do vận chuyển.',
      'Sản phẩm không đúng mô tả đã xác nhận với khách hàng.',
    ],
  ),
  PageSectionData(
    title: 'Quy trình xử lý',
    lines: [
      'Gửi thông tin và ảnh trong vòng 2 giờ sau khi nhận hàng.',
      'CSKH xác minh và thống nhất phương án đổi/trả phù hợp.',
    ],
  ),
];

const termsPageSections = <PageSectionData>[
  PageSectionData(
    title: 'Tài khoản và đặt hàng',
    lines: [
      'Người dùng cần cung cấp thông tin chính xác khi tạo tài khoản.',
      'Đơn hàng được xử lý sau khi xác nhận thanh toán thành công.',
    ],
  ),
  PageSectionData(
    title: 'Sở hữu trí tuệ',
    lines: [
      'Nội dung thương hiệu thuộc sở hữu của Phương Loan Bakery.',
      'Không sử dụng nội dung vì mục đích thương mại khi chưa được chấp thuận.',
    ],
  ),
];

const membershipPageSections = <PageSectionData>[
  PageSectionData(
    title: 'Cách tích điểm',
    lines: [
      'Mỗi 10.000đ chi tiêu nhận 1 điểm.',
      'Điểm tự động cộng sau khi đơn hàng hoàn tất.',
    ],
  ),
  PageSectionData(
    title: 'Điều kiện duy trì',
    lines: [
      'Hệ thống xét hạng dựa trên tổng điểm tích lũy.',
      'Quyền lợi hạng cao bao gồm ưu đãi và hỗ trợ ưu tiên.',
    ],
  ),
];
