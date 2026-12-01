// Khuôn mẫu trình bày chung cho các Báo cáo Chuyên đề CAMS
// Bám sát bố cục và định dạng của các Chuyên đề mẫu (PTIT - Cơ sở tại TP. HCM - Khoa Viễn thông II).

#let chuyen-de-doc(
  so-chuyen-de: 1,
  ten-chuyen-de: "",
  chu-tri: "Nguyễn Quốc Việt",
  nhom-thuc-hien: "Nguyễn Quốc Việt, Nguyễn Phan Kiên, Nguyễn Trần Đạt Phú",
  huong-dan: "ThS. Phan Thanh Toản",
  thoi-gian: "TP. Hồ Chí Minh, tháng 12 năm 2026",
  has-figures: false,
  has-tables: false,
  bib-file: "references.bib",
  body,
) = {
  set document(title: "Báo cáo Chuyên đề " + str(so-chuyen-de) + " - " + ten-chuyen-de)
  set text(
    font: ("Times New Roman", "Liberation Serif"),
    size: 13pt,
    lang: "vi",
  )

  // --- TRANG BÌA (giống mẫu PDF: không khung, canh giữa, đánh số trang i ở góc phải dưới) ---
  set page(
    paper: "a4",
    margin: (left: 3cm, right: 2cm, top: 2.5cm, bottom: 2.5cm),
    numbering: "i",
    number-align: right + bottom,
  )
  counter(page).update(1)

  {
    set par(justify: false, first-line-indent: 0pt, leading: 0.7em)
    align(center)[
      #text(size: 16pt, weight: "bold")[
        HỌC VIỆN CÔNG NGHỆ BƯU CHÍNH VIỄN THÔNG \
        CƠ SỞ TẠI TP. HỒ CHÍ MINH \
        KHOA VIỄN THÔNG II
      ]

      #v(3.2cm)
      #text(size: 15pt, weight: "bold")[
        BÁO CÁO CHUYÊN ĐỀ #so-chuyen-de
      ]

      #v(1.6cm)
      #text(size: 13.5pt, weight: "bold")[
        #upper(ten-chuyen-de)
      ]

      #v(2.4cm)
      #text(size: 13pt, weight: "bold")[
        Chủ trì: #chu-tri
      ]
      #if nhom-thuc-hien != "" [
        #v(0.35cm)
        #text(size: 12pt)[
          Nhóm thực hiện: #nhom-thuc-hien
        ]
      ]
      #if huong-dan != "" [
        #v(0.25cm)
        #text(size: 12pt)[
          Giảng viên hướng dẫn: #huong-dan
        ]
      ]

      #v(1fr)
      #text(size: 12.5pt)[
        #thoi-gian
      ]
      #v(2.5cm)
    ]
  }

  // --- MỤC LỤC ---
  pagebreak()
  counter(page).update(1)
  {
    set par(justify: false, first-line-indent: 0pt)
    align(center, text(size: 13pt, weight: "bold")[MỤC LỤC])
    v(0.5cm)
    show outline.entry.where(level: 1): it => {
      v(0.3em)
      strong(it)
    }
    outline(title: none, depth: 2, indent: 1.2em)
  }

  // --- DANH MỤC HÌNH VẼ (nếu có) ---
  if has-figures {
    pagebreak()
    set par(justify: false, first-line-indent: 0pt)
    align(center, text(size: 13pt, weight: "bold")[DANH MỤC HÌNH VẼ])
    v(0.5cm)
    outline(title: none, target: figure.where(kind: image))
  }

  // --- DANH MỤC BẢNG BIỂU (nếu có) ---
  if has-tables {
    pagebreak()
    set par(justify: false, first-line-indent: 0pt)
    align(center, text(size: 13pt, weight: "bold")[DANH MỤC BẢNG BIỂU])
    v(0.5cm)
    outline(title: none, target: figure.where(kind: table))
  }

  // --- NỘI DUNG CHÍNH ---
  pagebreak()
  set page(
    numbering: "1",
    number-align: right + bottom,
  )
  counter(page).update(1)

  set par(
    justify: true,
    first-line-indent: (amount: 1cm, all: true),
    leading: 0.72em,
    spacing: 0.9em,
  )

  // Tiêu đề cấp 1: Tên chuyên đề lặp lại ở đầu trang 1 (không đánh số)
  // Tiêu đề cấp 2: Mục I., II. theo đúng mẫu
  set heading(numbering: (..nums) => {
    let arr = nums.pos()
    if arr.len() == 2 {
      numbering("I.", arr.at(1))
    }
  })

  show heading.where(level: 1): it => {
    set par(justify: false, first-line-indent: 0pt)
    align(center, text(size: 13.5pt, weight: "bold")[#upper(it.body)])
    v(0.4cm)
  }

  show heading.where(level: 2): it => {
    set par(justify: false, first-line-indent: 0pt)
    v(0.3cm)
    block(sticky: true)[
      #text(size: 13pt, weight: "bold")[
        #counter(heading).display() #h(0.4em) #it.body
      ]
    ]
    v(0.15cm)
  }

  // Định dạng Hình và Bảng theo mẫu: Hình 1:, Hình 2:, ... (chú thích dưới); Bảng 1:, ... (chú thích trên)
  set figure(numbering: "1")
  show figure.where(kind: image): set figure(supplement: [Hình])
  show figure.where(kind: table): set figure(supplement: [Bảng])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: it => {
    set par(justify: false, first-line-indent: 0pt)
    text(size: 12pt, style: "italic")[#it]
  }

  // Lặp lại tiêu đề chuyên đề ở đầu trang 1
  heading(level: 1, numbering: none)[#upper(ten-chuyen-de)]

  body

  // --- TÀI LIỆU THAM KHẢO ---
  if bib-file != none {
    pagebreak()
    set par(justify: true, first-line-indent: 0pt)
    {
      set text(lang: "en")
      bibliography(
        bib-file,
        title: [TÀI LIỆU THAM KHẢO],
        style: "ieee",
      )
    }
  }
}

// Helper vẽ bảng gọn, sạch chuẩn báo cáo khoa học
#let cd-table(columns: auto, header: (), rows: (), caption: none) = {
  figure(
    kind: table,
    caption: caption,
    {
      set par(justify: false, first-line-indent: 0pt, leading: 0.55em)
      set text(size: 11.5pt)
      table(
        columns: columns,
        align: left + horizon,
        inset: 6pt,
        stroke: 0.5pt + black,
        table.header(..header.map(h => strong(h))),
        ..rows.flatten(),
      )
    },
  )
}

// Helper khung giữ chỗ cho hình vẽ cần tự chèn/vẽ
#let figure-placeholder(caption: [], description: []) = {
  figure(
    kind: image,
    caption: caption,
    rect(
      width: 92%,
      inset: 14pt,
      stroke: (dash: "dashed", paint: luma(100), thickness: 0.8pt),
      fill: luma(248),
      align(left)[
        #set par(justify: false, first-line-indent: 0pt)
        #text(size: 11pt, weight: "bold")[Ghi chú hình cần chèn/vẽ:] \
        #text(size: 11pt)[#description]
      ],
    ),
  )
}

