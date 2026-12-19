// bookforge style: practical-a5-coauthor — practical-a5 의 공저 파생(2026-10-11 GPT-6 Astra 공저 1권).
//   추가: 장 시작 면(book.json chapter_opener, 장 저자 = outline summary) · 저자별 카드 사진(author_photos)
//         · "부록 A" 라벨 · 장 머리 아래 저자 줄.
// 원본: practical-a5 — practical 팩의 A5(148×210) 파생.
// 차이: 런인(run-in) 장 머리(장마다 개면하지 않음) · 파트 밴드(::: info) · 실습 프롬프트 패널(::: tip)
//       · 특별선물 카드(::: warn) · 다면 흐름 목차 · 사용자 표지 이미지(assets/cover.png) 풀블리드.
// This file is snapshotted into <book>/typeset/_style/ next to base.typ + meta.json.
#import "base.typ": *
#let code-font = ("KoPubWorldDotum",)

#let meta = json("meta.json")

// book.json "page": {w,h,top,bottom,left,right}(mm) 이 있으면 면 크기·여백을 그 값으로(종이책 겸용 154×216 = A5 + 사방 3mm).
// 2026-12-07 복구: GPT6-Astra 2권(2026-11-13 조판)이 쓰던 설정. 판면 크기(118×174mm)는 같고 면만 커진다.
#let pg = meta.at("page", default: (:))
#let theme-tokens = default-tokens + (
  trim: (w: pg.at("w", default: 148) * 1mm, h: pg.at("h", default: 210) * 1mm),
  margin: (top: pg.at("top", default: 19) * 1mm, bottom: pg.at("bottom", default: 17) * 1mm,
           left: pg.at("left", default: 16) * 1mm, right: pg.at("right", default: 14) * 1mm),
  brand: rgb(meta.at("brand", default: "#16365f")),
  brand-light: rgb(meta.at("brand_light", default: "#e7edf6")),
  ink: rgb("#20242a"),
  muted: rgb("#5f6873"),
    // 전 서체 KoPubWorld 돋움(Light 300 / Medium 500 / Bold 700) — 본문은 Medium, 표제·라벨은 Bold
  body-font: ("KoPubWorldDotum",),
  sans-font: ("KoPubWorldDotum",),
  display-font: ("KoPubWorldDotum",),
  body-size: 9.8pt,       // 9.8pt / 행송 18.28pt(27행 격자)
  // KoPubWorld 돋움 9.8pt 의 행 상자는 4.9pt(실측: leading 1.137em → pitch 16.04) — 18.28 을 맞추려면 13.38pt
  body-leading: 1.597em,   // 24행 격자(20.55pt) — 이신우 요청으로 줄간격 확대(2026-09-24)
  heading2-size: 11.3pt,
  heading3-size: 9.5pt,
)

#let TT = theme-tokens
#let grid-pitch = 20.55pt  // 기준선 격자 1행 — 판면 174mm(493.2pt) = 24행
// 제목 여백 상수(블록 above/below). 문단 간격(실측 31pt)보다 중제목 위가 넓어야 절 구분이 보인다.
#let h2-above = 2.35 * grid-pitch
#let h2-below = 0.8 * grid-pitch
#let h3-above = 1.4 * grid-pitch
#let h3-below = 0.55 * grid-pitch
#let ch-head-below = 1.0 * grid-pitch   // 장 제목 → 첫 문단

// ---- 컬러 토큰 -------------------------------------------------------------
#let c-brand = TT.brand
#let c-pale = TT.brand-light
#let c-deep = TT.brand.darken(30%)
#let c-high = rgb("#e8c874")            // 표지 금색 계열 — 브랜드 색면 위 라벨 전용
#let c-rule = rgb("#d9dcde")
#let c-panel = rgb("#f2f5f9")           // 프롬프트 패널 바탕
#let c-cover-bg = rgb("#00162c")        // 표지 이미지 가장자리 실측색(레터박스 바탕)

// ---- 장 머리 정보: 제목 문자열은 그대로 두고 라벨·번호만 파생한다 --------------
#let ko-chapters = meta.at("chapter_numbering", default: "numeric") == "korean"
// 칩이 번호를 대신 보여 줄 때 제목 앞의 "N장 "·"제N장 "은 표시에서만 뗀다(차례 행에는 칩과 한 줄이라 원문 그대로 읽힘)
#let strip-ch(title) = title.replace(regex("^(제?[0-9]+장|부록\\s*[A-Z])\\s+"), "")
#let ch-info(title) = {
  let m = title.match(regex("^제?([0-9]+)장\\s"))
  if m != none {
    let n = int(m.captures.at(0))
    // book.json "chapter_numbering": "korean" → 번호 칩을 "01" 대신 "1장"으로(차례·장 머리·머리글 통일)
    return (label: "CHAPTER", num: n, chip: if ko-chapters { "제" + str(n) + "장" } else { numpad(n) })
  }
  let a = title.match(regex("^부록\\s*([0-9]+)"))
  if a != none {
    return (label: "APPENDIX", num: int(a.captures.at(0)), chip: none)
  }
  // 공저: "부록 A …" — 라벨 APPENDIX A, 칩은 "부록"(차례에서 장 칩 "1장"과 같은 칸)
  let al = title.match(regex("^부록\\s*([A-Z])\\s"))
  if al != none {
    return (label: "APPENDIX " + al.captures.at(0), num: none, chip: if ko-chapters { "부록 " + al.captures.at(0) } else { al.captures.at(0) })
  }
  if title.starts-with("프롤로그") { return (label: "PROLOGUE", num: none, chip: none) }
  if title.starts-with("에필로그") { return (label: "EPILOGUE", num: none, chip: none) }
  if title.starts-with("결론") { return (label: "CONCLUSION", num: none, chip: none) }
  if title.starts-with("들어가며") { return (label: "PROLOGUE", num: none, chip: none) }
  if title.starts-with("나가며") { return (label: "EPILOGUE", num: none, chip: none) }
  if title == "부록" { return (label: "APPENDIX", num: none, chip: none) }
  (label: none, num: none, chip: none)
}

// ---- 표지: 사용자 제공 이미지(assets/cover.png)를 판형 안에 통째로(contain) ----------
// 이미지 비율이 A5(0.705)와 달라도 자르지 않는다 — 남는 여백은 이미지 가장자리색(book.json
// cover_bg, 기본 #00162c)으로 채운다. 표지 글자가 가장자리 가까이 있어 크롭은 금지.
#let cover-image(meta) = {
  let t = TT
  page(margin: 0mm, header: none, footer: none, fill: rgb(meta.at("cover_bg", default: "#00162c")), {
    if "_cover_art" in meta {
      place(center + horizon,
        image(meta._cover_art, width: t.trim.w, height: t.trim.h, fit: "contain"))
    } else {
      // 폴백: 벡터 타이포 표지
      set par(justify: false, first-line-indent: 0em)
      set text(font: t.display-font, fill: white)
      place(top + left, dx: 16mm, dy: 40mm,
        box(width: 116mm, text(size: 34pt, weight: "bold", tracking: -0.03em, keep-words(meta.title))))
      place(top + left, dx: 16mm, dy: 120mm,
        box(width: 116mm, text(size: 12pt, weight: "medium", meta.at("subtitle", default: ""))))
      place(bottom + left, dx: 16mm, dy: -18mm, text(size: 10pt, weight: "bold", meta.at("author", default: "")))
    }
  })
}

#let make-cover(meta) = cover-image(meta)

// ---- 속표지 --------------------------------------------------------------------
#let a5-title-page(meta, t) = {
  page(header: none, footer: none, {
    set par(justify: false, first-line-indent: 0em)
    set text(font: t.display-font)
    v(20%)
    rect(width: 14mm, height: 1.2pt, fill: c-brand)
    v(5mm)
    // 표지와 같은 줄 나눔(book.json cover.title_lines, "|" 는 표지 강조 표시라 뗀다)이 있으면 그대로
    let tl = meta.at("cover", default: (:)).at("title_lines", default: none)
    text(size: 24pt, weight: "bold", fill: t.ink, tracking: -0.02em,
      if tl != none { tl.map(x => keep-words(x.replace("|", ""))).join(linebreak()) } else { keep-words(meta.title) })
    if "subtitle" in meta and meta.subtitle != none {
      v(1.1em)
      text(size: 11pt, weight: "medium", fill: c-deep, keep-words(meta.subtitle))
    }
    v(1fr)
    set text(size: 9.5pt, fill: t.ink)
    if "author_role" in meta {
      text(fill: t.muted, meta.author_role)
      linebreak()
    }
    if "author" in meta {
      text(weight: "bold", meta.author)
      text(" 지음")
    }
    v(6mm)
    if "publisher_logo" in meta {
      image("../../assets/" + meta.publisher_logo, height: 8.5mm)
    } else {
      text(size: 8.5pt, weight: "bold", tracking: 0.14em, fill: t.muted,
        meta.at("publisher", default: "bookforge"))
    }
    v(8%)
  })
}

// ---- 판권면: 출판사 판권 양식(book.json colophon 객체) + 출판사 로고 -------------------
// colophon 객체가 없으면 기본 표기(제목·지은이·펴낸곳·발행일)만 싣는다.
#let colophon(meta, t) = {
  pagebreak(weak: true)
  page(header: none, footer: none, {
    set text(font: t.sans-font, size: 8.6pt, fill: t.ink)
    set par(first-line-indent: 0em, justify: false, leading: 0.75em, spacing: 0.9em)
    let c = meta.at("colophon", default: (:))
    v(1fr)
    text(size: 13pt, weight: "bold", tracking: -0.02em, meta.title)
    if "subtitle" in meta and meta.subtitle != none {
      linebreak()
      text(size: 9pt, fill: t.muted, meta.subtitle)
    }
    v(5mm)
    line(length: 100%, stroke: 0.5pt + c-rule)
    v(3mm)
    let row(k, v) = (text(fill: t.muted, k), v)
    let rows = ()
    if "issued" in c { rows += row("발행일", c.issued) }
    if "author" in meta { rows += row("지은이", meta.author) }
    if "editor" in c { rows += row("편집", c.editor) }
    if "issuer" in c { rows += row("발행인", c.issuer) }
    rows += row("펴낸곳", c.at("publisher_full", default: meta.at("publisher", default: "")))
    if "registration" in c { rows += row("출판등록", c.registration) }
    if "address" in c { rows += row("주소", c.address) }
    if "phone" in c { rows += row("대표전화", c.phone) }
    if "website" in c { rows += row("홈페이지", c.website) }
    if "isbn" in c { rows += row("ISBN", c.isbn) }
    if "price" in c { rows += row("정가", c.price) }
    grid(columns: (17mm, 1fr), row-gutter: 2.4mm, column-gutter: 2mm, ..rows)
    v(3mm)
    line(length: 100%, stroke: 0.5pt + c-rule)
    v(3mm)
    if "rights" in c { text(size: 8pt, fill: t.muted, c.rights) }
    if "font_note" in c { linebreak(); text(size: 7.5pt, fill: t.muted, c.font_note) }
    if "publisher_logo" in meta {
      v(7mm)
      image("../../assets/" + meta.publisher_logo, height: 8mm)
    }
    v(6mm)
  })
}

// ---- 목차: 정확히 두 면 · 판면 위아래 꽉 채움(행 사이 1fr 분배) · 장 레벨만 · 부 그룹 --------
// 면 나눔 위치는 부 경계 중 두 면 분량이 가장 비슷해지는 곳을 자동 선택한다(1면은 표제 몫을 뺀다).
// 행 = [번호 칩 · 제목 · 쪽번호], 쪽번호는 제목 첫 줄과 같은 기준선(그리드 상단 정렬).
#let toc-head-units = 6.5       // 1면 표제 블록이 차지하는 분량(행 단위 환산)
#let toc-split(items) = {
  let w = items.map(it => if it.value.kind == "part" { 1.9 } else { 1.0 })
  let total = w.sum()
  let best = calc.quo(items.len(), 2)
  let bd = none
  for (i, it) in items.enumerate() {
    if it.value.kind == "part" and i > 0 {
      let a = w.slice(0, i).sum() + toc-head-units
      let d = calc.abs(a - (total - w.slice(0, i).sum()))
      if bd == none or d < bd { bd = d; best = i }
    }
  }
  best
}

#let toc-row(it, t) = {
  let val = it.value
  if val.kind == "part" {
    block(width: 100%, breakable: false, above: 0pt, below: 0pt, {
      grid(columns: (auto, 1fr), column-gutter: 3mm, align: (left + horizon, left + horizon),
        box(fill: c-brand, radius: 1.2mm, inset: (x: 2.2mm, y: 1.3mm),
          text(font: t.sans-font, size: 7.3pt, weight: "bold", tracking: 0.16em, fill: white, val.label)),
        text(font: t.sans-font, size: 10.5pt, weight: "bold", fill: c-brand, val.title))
      v(1.8mm)
      line(length: 100%, stroke: 0.5pt + c-brand.transparentize(55%))
    })
  } else {
    let pno = counter(page).at(it.location()).first()
    block(width: 100%, breakable: false, above: 0pt, below: 0pt,
      link(it.location(), grid(
        columns: (if ko-chapters { 13mm } else { 9mm }, 1fr, 10mm), column-gutter: 2.2mm,
        align: (left + top, left + top, right + top),
        if val.chip != none {
          box(inset: (y: 0.2mm), text(font: t.sans-font, size: 9pt, weight: "bold", fill: c-brand,
            number-width: "tabular", val.chip))
        } else {
          box(inset: (top: 1.3mm), rect(width: 3mm, height: 0.8pt, fill: c-rule))
        },
        text(font: t.sans-font, size: 10pt, weight: "medium", fill: t.ink,
          if ko-chapters and val.chip != none { strip-ch(val.title) } else { val.title }),
        text(font: t.sans-font, size: 10pt, weight: "bold", fill: c-deep,
          number-width: "tabular", str(pno)))))
  }
}

// 한 면 분량: 행 사이를 1fr(부 앞은 2.2fr)로 나눠 주어진 높이를 위아래 꽉 채운다
#let toc-column(items, t, height) = block(width: 100%, height: height, breakable: false, {
  set par(justify: false, first-line-indent: 0em, leading: 0.55em, spacing: 0pt)
  show link: it => text(fill: t.ink, it)
  for (i, it) in items.enumerate() {
    if i > 0 { v(if it.value.kind == "part" { 2.2fr } else { 1fr }) }
    toc-row(it, t)
  }
})

// ---- 2단 차례(book.json "toc_depth": 2): 장 행 + 그 아래 절(==) 행, 여러 면으로 흐른다 ----------
// 장 수가 적고 절이 많은 책(예: 11장·116절)은 장만 두 면에 1fr 로 펼치면 면이 비어 보인다.
#let toc-sec-row(it, t) = {
  let pno = counter(page).at(it.location()).first()
  block(width: 100%, breakable: false, above: 0pt, below: 0pt,
    link(it.location(), grid(
      columns: (if ko-chapters { 13mm } else { 9mm }, 1fr, 10mm), column-gutter: 2.2mm,
      align: (left + top, left + top, right + top),
      [],
      text(font: t.sans-font, size: 8.6pt, weight: "medium", fill: t.ink.transparentize(18%), it.body),
      text(font: t.sans-font, size: 8.6pt, fill: t.muted, number-width: "tabular", str(pno)))))
}

#let plain-text(c) = {
  if type(c) == str { c }
  else if c.has("text") { c.text }
  else if c.has("children") { let r = c.children.map(plain-text).join(); if r == none { "" } else { r } }
  else if c.has("body") { plain-text(c.body) }
  // 제목 속 따옴표('조사 위임')는 smartquote 요소라 글자로 풀어야 차례에 찍힌다(2026-12-07, 빈칸으로 빠지던 것)
  else if c.func() == smartquote { if c.at("double", default: true) { "\"" } else { "'" } }
  else { " " }
}

// 공저 2면 차례: 장 = 옅은 색 띠(번호 칩·제목·집필자·쪽), 절 = 번호 강조 + 점선 + 쪽.
// 정확히 두 면 — 장 경계 중 두 면의 밀도(행 수 ÷ 높이)가 가장 비슷한 곳에서 나누고, 행 사이를 fr 로 나눠 판면을 위아래 꽉 채운다.
#let toc2-head1 = 33mm
#let toc2-head2 = 11mm
#let toc2-ch-row(it, t) = {
  let val = it.value
  let pno = counter(page).at(it.location()).first()
  let au = val.at("author", default: none)
  link(it.location(), block(width: 100%, breakable: false, above: 0pt, below: 0pt,
    fill: c-pale, radius: 1.6mm, inset: (x: 2.2mm, y: 2.3mm),
    grid(columns: (12mm, 1fr, auto, 9mm), column-gutter: 2.2mm,
      align: (center + horizon, left + horizon, right + horizon, right + horizon),
      if val.chip != none {
        box(width: 12mm, fill: c-brand, radius: 1mm, inset: (y: 1.1mm),
          align(center, text(font: t.sans-font, size: 7.4pt, weight: "bold", fill: white, val.chip)))
      } else { [] },
      text(font: t.sans-font, size: 9.8pt, weight: "bold", fill: c-deep,
        if ko-chapters and val.chip != none { strip-ch(val.title) } else { val.title }),
      if au != none { text(font: t.sans-font, size: 7.4pt, weight: "medium", fill: t.muted, au) } else { [] },
      text(font: t.sans-font, size: 10pt, weight: "bold", fill: c-brand, number-width: "tabular", str(pno)))))
}
#let toc2-sec-row(it, t) = {
  let pno = counter(page).at(it.location()).first()
  let txt = plain-text(it.body)
  // book.json "toc_num_styles": true 일 때만 「01」「3.1」「1.」 형식도 절 번호로 본다(2026-12-14, 장마다 번호 형식이 다른 공저용). 없으면 종전 그대로
  let m = txt.match(regex(if meta.at("toc_num_styles", default: false) { "^([0-9]+-[0-9]+|[0-9]+\.[0-9]+|[0-9]{2}|[0-9]+\.|A[0-9]+\.)\s+(.+)$" } else { "^([0-9]+-[0-9]+|A[0-9]+\.)\s+(.+)$" }))
  let num = if m != none { m.captures.at(0) } else { none }
  let body = if m != none { m.captures.at(1) } else { txt }
  link(it.location(), block(width: 100%, breakable: false, above: 0pt, below: 0pt, inset: (left: 4.4mm, right: 2.2mm),
    grid(columns: (9.8mm, auto, 1fr, 8mm), rows: 3.3mm, column-gutter: 1.6mm,
      align: (left + bottom, left + bottom, left + bottom, right + bottom),
      if num != none {
        text(font: t.sans-font, size: 8.2pt, weight: "bold", fill: c-brand, number-width: "tabular", num)
      } else {
        // 번호 없는 절(들어가며·마치며·참고자료)은 작은 사각 표지 — 같은 급수 안에 넣어야 행 높이가 번호 행과 같다
        text(size: 8.2pt, box(inset: (left: 0.4mm, bottom: 0.9mm), rect(width: 1.3mm, height: 1.3mm, fill: c-brand.transparentize(45%))))
      },
      text(font: t.sans-font, size: 8.5pt, weight: "medium", fill: t.ink, body),
      box(width: 100%, inset: (bottom: 0.9mm), line(length: 100%,
        stroke: (paint: c-rule.darken(12%), thickness: 0.6pt, dash: "dotted"))),
      text(font: t.sans-font, size: 8.4pt, fill: t.muted, number-width: "tabular", str(pno)))))
}
#let toc2-groups() = {
  let groups = ()
  for it in query(selector(<bf-ch>).or(heading.where(level: 2))) {
    if it.func() == metadata { groups.push((ch: it, secs: ())) }
    else if groups.len() > 0 { groups.at(-1).secs.push(it) }
  }
  groups
}
#let toc2-split(groups, h1, h2) = {
  // 장 띠 1개 = 절 행 2.2개 분량
  let w = groups.map(g => 2.2 + g.secs.len())
  let best = 1
  let bd = none
  for k in range(1, groups.len()) {
    let d = calc.abs(w.slice(0, k).sum() / h1 - w.slice(k).sum() / h2)
    if bd == none or d < bd { bd = d; best = k }
  }
  best
}
#let toc2-column(groups, t, height) = block(width: 100%, height: height, breakable: false, {
  set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
  show link: it => text(fill: t.ink, it)
  for (gi, g) in groups.enumerate() {
    if gi > 0 { v(2.6fr) }
    toc2-ch-row(g.ch, t)
    for s in g.secs { v(1fr); toc2-sec-row(s, t) }
  }
})
// 2026-12-14 절이 많은 공저(7장·85절)용: book.json "toc_pages": 3 이상이면 그 면 수로 나눈다(없으면 종전 2면 그대로).
// 면마다 높이에 비례한 분량이 되도록 장 경계에서 자른다.
#let toc2-splits(groups, hs) = {
  let w = groups.map(g => 2.2 + g.secs.len())
  let total-w = w.sum()
  let total-h = hs.sum()
  let cuts = ()
  let acc-h = 0
  let prev = 0
  for i in range(hs.len() - 1) {
    acc-h += hs.at(i)
    let target = total-w * acc-h / total-h
    let best = prev + 1
    let bd = none
    for k in range(prev + 1, groups.len() - (hs.len() - 2 - i)) {
      let d = calc.abs(w.slice(0, k).sum() - target)
      if bd == none or d < bd { bd = d; best = k }
    }
    cuts.push(best)
    prev = best
  }
  cuts
}
#let a5-toc-deep-n(meta, t, title, np) = {
  let body-h = t.trim.h - t.margin.top - t.margin.bottom
  for i in range(np) {
    page(header: none, footer: none, context {
      let groups = toc2-groups()
      let hs = range(np).map(j => (body-h - if j == 0 { toc2-head1 } else { toc2-head2 }) / 1mm)
      let cuts = (0,) + toc2-splits(groups, hs) + (groups.len(),)
      set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
      if i == 0 {
        block(height: toc2-head1, width: 100%, below: 0pt, {
          place(top + left, text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.26em,
            fill: c-deep, "CONTENTS"))
          place(top + left, dy: 6.5mm, text(font: t.display-font, size: 23pt, weight: "bold",
            tracking: -0.03em, fill: t.ink, top-edge: "cap-height", title))
          place(top + right, dy: 12.2mm, text(font: t.sans-font, size: 7.2pt, weight: "medium",
            fill: t.muted, meta.at("title", default: "")))
          place(top + left, dy: 24mm, rect(width: 100%, height: 1.6pt, fill: c-brand))
          place(top + left, dy: 24mm, rect(width: 26mm, height: 1.6pt, fill: c-high))
        })
      } else {
        block(height: toc2-head2, width: 100%, below: 0pt, {
          place(top + left, text(font: t.sans-font, size: 7pt, weight: "bold", tracking: 0.26em,
            fill: c-deep, "CONTENTS"))
          place(top + left, dy: 4.6mm, rect(width: 100%, height: 0.8pt, fill: c-brand.transparentize(40%)))
          place(top + left, dy: 4.6mm, rect(width: 26mm, height: 0.8pt, fill: c-high))
        })
      }
      toc2-column(groups.slice(cuts.at(i), cuts.at(i + 1)), t, body-h - if i == 0 { toc2-head1 } else { toc2-head2 })
    })
  }
}
#let a5-toc-deep(meta, t, title: "차례") = {
  let body-h = t.trim.h - t.margin.top - t.margin.bottom
  if meta.at("toc_pages", default: 2) > 2 { return a5-toc-deep-n(meta, t, title, meta.toc_pages) }
  page(header: none, footer: none, context {
    let groups = toc2-groups()
    let k = toc2-split(groups, (body-h - toc2-head1) / 1mm, (body-h - toc2-head2) / 1mm)
    set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
    block(height: toc2-head1, width: 100%, below: 0pt, {
      place(top + left, text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.26em,
        fill: c-deep, "CONTENTS"))
      place(top + left, dy: 6.5mm, text(font: t.display-font, size: 23pt, weight: "bold",
        tracking: -0.03em, fill: t.ink, top-edge: "cap-height", title))
      place(top + right, dy: 12.2mm, text(font: t.sans-font, size: 7.2pt, weight: "medium",
        fill: t.muted, meta.at("title", default: "")))
      place(top + left, dy: 24mm, rect(width: 100%, height: 1.6pt, fill: c-brand))
      place(top + left, dy: 24mm, rect(width: 26mm, height: 1.6pt, fill: c-high))
    })
    toc2-column(groups.slice(0, k), t, body-h - toc2-head1)
  })
  page(header: none, footer: none, context {
    let groups = toc2-groups()
    let k = toc2-split(groups, (body-h - toc2-head1) / 1mm, (body-h - toc2-head2) / 1mm)
    set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
    block(height: toc2-head2, width: 100%, below: 0pt, {
      place(top + left, text(font: t.sans-font, size: 7pt, weight: "bold", tracking: 0.26em,
        fill: c-deep, "CONTENTS"))
      place(top + left, dy: 4.6mm, rect(width: 100%, height: 0.8pt, fill: c-brand.transparentize(40%)))
      place(top + left, dy: 4.6mm, rect(width: 26mm, height: 0.8pt, fill: c-high))
    })
    toc2-column(groups.slice(k), t, body-h - toc2-head2)
  })
}

#let a5-toc(meta, t, title: "차례") = {
  if meta.at("toc_depth", default: 1) == 2 { return a5-toc-deep(meta, t, title: title) }
  let body-h = t.trim.h - t.margin.top - t.margin.bottom
  let head-h = 33mm
  page(header: none, footer: none, context {
    let items = query(selector(<bf-part>).or(<bf-ch>))
    let k = toc-split(items)
    set par(justify: false, first-line-indent: 0em)
    // 표제 블록은 고정 좌표로(흐름 배치는 23pt 표제의 행 상자 때문에 괘선이 글자에 붙었다)
    block(height: head-h, width: 100%, below: 0pt, {
      place(top + left, text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.26em,
        fill: c-deep, "CONTENTS"))
      place(top + left, dy: 6.5mm, text(font: t.display-font, size: 23pt, weight: "bold",
        tracking: -0.03em, fill: t.ink, top-edge: "cap-height", title))
      place(top + left, dy: 24mm, rect(width: 100%, height: 1.6pt, fill: c-brand))
    })
    toc-column(items.slice(0, k), t, body-h - head-h)
  })
  page(header: none, footer: none, context {
    let items = query(selector(<bf-part>).or(<bf-ch>))
    let k = toc-split(items)
    toc-column(items.slice(k), t, body-h)
  })
}

// ---- 런인 장 머리: 개면 없이 본문 흐름 안에 앉는다. 실제 level-1 heading(북마크·러닝)은 숨김 --
// 결속 단위(머리 + 첫 소제목 + 본문 2행)가 클수록 앞 면 꼬리가 짧아진다(G7-TAIL reach ≥ 0.70
// ⇔ 단위 ≤ 52mm). 그래서 파트는 별도 밴드가 아니라 머리 안의 한 줄 스트립으로 앉히고 간격을 죈다.
#let part-state = state("bf-part-pending", none)

#let bf-chapter(title, summary: none) = {
  let t = TT
  let info = ch-info(title)
  chapter-state.update(s => (num: s.num + 1, title: title))
  counter("bf-tbl-n").update(0)
  // 앞 장의 부동 그림(placement: auto)이 다음 장 머리 뒤로 흘러가지 않게 여기서 모두 내려놓는다
  // (2026-09-26 실측: 장 끝 그림 4점이 다음 장 안에 앉음)
  // 장 시작 면이 있으면 flush 를 하지 않는다 — 저자 카드 뒤 빈 면에 flush 요소가 앉아 백면이 생겼다(page() 개면이 대신한다)
  if not meta.at("chapter_opener", default: false) { place.flush() }
  // 공저: 장 시작 면(남색 전면) — 장 번호·제목·집필자. 북마크·차례 기준점(<bf-ch>)은 이 면에 둔다.
  let opener = meta.at("chapter_opener", default: false)
  if opener {
    // book.json opener_to: "odd"/"even" — 종이책 겸용일 때 장 시작 면을 한쪽 면에만(앞에 빈 면). 없으면 종전대로
    // 앞 장 끝 표지 — 꼬리말이 "앞 장 끝 면과 장 시작 면 사이의 빈 면"을 알아보고 쪽번호·제목을 숨긴다
    [#metadata(none) <bf-chend>]
    pagebreak(weak: true, to: meta.at("opener_to", default: none))
    page(margin: 0mm, header: none, footer: none, {
      // 첫 장 시작 면 = 인쇄 쪽번호 1(저자 카드 면에서 되감으면 빈 면이 하나 더 생겼다)
      // book.json page_numbering: "physical"(전자책: 표지=1) / "pod"(종이책: 속표지=1) 이면 되감지 않는다
      context if chapter-state.get().num == 1 and meta.at("page_numbering", default: none) == none { counter(page).update(1) }
      place(top + left, hide(heading(level: 1, outlined: true, bookmarked: true, title)))
      [#metadata((kind: "chapter", title: title, label: info.label, num: info.num, chip: info.chip, author: summary)) <bf-ch>]
      // 겹치는 두 장의 색면(qc 가구 판정 회피 — part-band 와 같은 방식)
      place(top + left, rect(width: TT.trim.w, height: TT.trim.h / 2 + 1mm, fill: c-brand, stroke: none))
      place(top + left, dy: TT.trim.h / 2 - 1mm, rect(width: TT.trim.w, height: TT.trim.h / 2 + 1mm, fill: c-brand, stroke: none))
      // 오른쪽 위 큰 번호(옅게)
      let big = if info.num != none { numpad(info.num) } else if info.label != none and info.label.starts-with("APPENDIX ") { info.label.slice(9) } else { "" }
      place(top + right, dx: -12mm, dy: 22mm, text(font: TT.display-font, size: 96pt, weight: "bold",
        fill: white.transparentize(86%), tracking: -0.04em, big))
      place(top + left, dx: 16mm, dy: 70mm, block(width: 116mm, {
        set par(justify: false, first-line-indent: 0em, leading: 0.85em, spacing: 0pt)
        set text(font: TT.display-font, fill: white)
        let lab = if info.label != none {
          info.label + (if info.num != none { " " + numpad(info.num) } else { "" })
        } else { "" }
        text(size: 8.5pt, weight: "bold", tracking: 0.3em, fill: c-high, lab)
        v(7mm)
        rect(width: 14mm, height: 1.6pt, fill: c-high, stroke: none)
        v(8mm)
        show regex("\S+"): it => box(it)
        // 장 번호 접두("제1장 "/"부록 A ")는 금색으로 같은 문단에 — 면 글자에 장 제목 원문이 그대로 남는다(qc G4)
        let pre = title.match(regex("^(제?[0-9]+장|부록\s*[A-Z])\s+"))
        // 줄 간격은 21pt 기준으로(문단 밖 9.8pt 에서 em 을 풀면 두 줄 제목이 겹쳤다 — 2026-10-11 검수)
        block({
          set text(size: 21pt, weight: "bold", tracking: -0.02em)
          set par(leading: 0.8em)   // KoPub 행 상자가 작아(≈0.5em) 줄 피치 ≈ 27pt
          if pre != none { text(fill: c-high, pre.text) }
          strip-ch(title)
        })
        if summary != none {
          v(12mm)
          text(size: 8pt, weight: "bold", tracking: 0.2em, fill: c-high, [WRITTEN#h(1.6mm)BY])
          v(3mm)
          text(size: 12.5pt, weight: "bold", tracking: 0.04em, summary)
        }
      }))
      place(bottom + left, dx: 16mm, dy: -16mm, text(font: TT.sans-font, size: 7.5pt,
        fill: white.transparentize(40%), tracking: 0.04em, meta.at("title", default: "")))
    })
  }
  // 위 간격은 블록 밖의 비-weak v — 머리가 다음 쪽으로 밀리면 간격은 앞 쪽 꼬리에 남고
  // 머리는 판면 상단에 앉는다(블록 above/weak v 는 밀린 블록과 함께 이동해 G7-FRAME 드리프트를 만든다).
  // 장 시작 면이 있으면 런인 머리는 생략(제목 중복) — 본문은 다음 면 맨 위에서 시작
  if not opener {
  v(1.2 * grid-pitch, weak: true)   // 면 중간 장 머리 위 여백(면 맨 위에서는 약한 간격이라 소거)
  block(width: 100%, sticky: true, breakable: false, above: 0pt, below: 0pt, {
    // 북마크·목차용 숨은 제목은 흐름 밖(place)에 — 흐름 안에 두면 heading 의 위아래 간격(≈36pt)이
    // 보이지 않게 남아 모든 장 머리 위에 빈 띠를 만든다(v4 실측).
    if not opener {
      place(top + left, hide(heading(level: 1, outlined: true, bookmarked: true, title)))
      [#metadata((kind: "chapter", title: title, label: info.label, num: info.num, chip: info.chip, author: summary)) <bf-ch>]
    }
    set par(justify: false, first-line-indent: 0em, leading: 0.45em, spacing: 0pt)
    set text(font: t.display-font)
    let label-txt = if info.label != none {
      info.label + (if info.num != none and not ko-chapters { " " + numpad(info.num) } else { "" })
    } else { none }
    context {
      let p = part-state.get()
      if p != none {
        // 파트 장: 파트 스트립이 괘선 행을 대신한다(결속 단위 ≤ 52mm 유지). 우측에 장 라벨.
        block(width: 100%, fill: c-brand, radius: 2mm, inset: (x: 5mm, y: 4.5mm), below: 4mm,
          grid(columns: (auto, 1fr, auto), column-gutter: 4mm,
            align: (left + horizon, left + horizon, right + horizon),
            text(size: 8pt, weight: "bold", tracking: 0.22em, fill: c-high, p.label),
            text(size: 12.5pt, weight: "bold", fill: white, tracking: -0.01em, p.title),
            if label-txt != none {
              text(size: 7pt, weight: "bold", tracking: 0.2em, fill: white.transparentize(12%),
                number-width: "tabular", label-txt)
            } else { none }))
      } else {
        // 일반 장: 괘선 + 우측 라벨(CHAPTER 03 / APPENDIX 02 / PROLOGUE)을 한 줄에
        grid(columns: (1fr, auto), column-gutter: 2.5mm, align: (left + horizon, right + horizon),
          rect(width: 100%, height: 1.6pt, fill: c-brand),
          if label-txt != none {
            text(size: 7.3pt, weight: "bold", tracking: 0.2em, fill: c-deep, number-width: "tabular", label-txt)
          } else { none })
        v(2mm)
      }
    }
    part-state.update(none)
    if info.chip != none {
      grid(columns: (auto, 1fr), column-gutter: 3mm, align: (left + top, left + top),
        text(size: 21pt, weight: "bold", fill: c-brand, tracking: -0.03em,
          number-width: "tabular", top-edge: "cap-height", info.chip),
        // "제N장 " 접두는 번호 칩과 겹치므로 머리에서만 뗀다(목차·북마크는 원문 제목)
        block(inset: (top: 0.5mm), text(size: 12.5pt, weight: "bold", fill: t.ink, tracking: -0.02em,
          keep-words(strip-ch(title)))))
    } else {
      text(size: 12.5pt, weight: "bold", fill: t.ink, tracking: -0.02em, keep-words(title))
    }
    if summary != none {
      v(2mm)
      text(font: t.sans-font, size: 9pt, fill: t.muted, summary)
    }
    v(2.6mm)
  })
  // 장 머리 아래 본문 5행(+중제목 1개)이 따라오게: 머리(sticky) 뒤에 보이지 않는 48mm 예약 블록을
  // 놓고 되감는다. 자리가 모자라면 예약 블록과 머리가 함께 다음 면으로 간다(위치 조회 없음 → 레이아웃 수렴).
  // 앞 면 꼬리는 CH_CLOSE_APPROVED 승인 대상.
  block(width: 100%, height: 48mm, breakable: false, above: 0pt, below: 0pt)
  v(-48mm)
  // 장 제목 뒤 여백은 약한 간격으로 — 뒤에 중제목이 와도 h2-above(48pt)가 더해지지 않고 이 값이 대신한다
  // (블록 below 로 주면 장 제목→중제목이 68pt 로 벌어졌다)
  v(ch-head-below, weak: true)
  }
}

// ---- 파트 (::: info PART 0N / 본문 = 부 제목 원문): 다음 장 머리에 스트립으로 합쳐진다 -----
// 부 간지: 전면 남색 단독 면(2026-09-24 이신우 결정 "부는 새 면에서 시작"의 구현).
// 면 상단 띠 방식은 부 직전 장의 마지막 프롬프트 패널만 넘어온 짧은 꼬리 면을 반복해서 만들었다.
// 전면 간지는 앞 면을 '다음 면 전면 도판' 밀림으로 만들어 꼬리 판정에서 빼고, 부 구분도 뚜렷하다.
#let part-band(label, body) = {
  pagebreak(weak: true)
  page(margin: 0mm, header: none, footer: none, {
    [#metadata((kind: "part", label: label, title: body)) <bf-part>]
    // 전면 색면을 겹치는 두 장으로 — 판형과 같은 크기의 사각형 한 장은 qc 의 가구(모든 면 흰 바탕) 지문과
    // 같아져 전면 도판으로 인식되지 않는다(pagemetrics.collect_furniture).
    place(top + left, rect(width: TT.trim.w, height: TT.trim.h / 2 + 1mm, fill: c-brand, stroke: none))
    place(top + left, dy: TT.trim.h / 2 - 1mm, rect(width: TT.trim.w, height: TT.trim.h / 2 + 1mm, fill: c-brand, stroke: none))
    place(top + left, dx: 16mm, dy: 74mm, block(width: 116mm, {
      set par(justify: false, first-line-indent: 0em, leading: 0.55em, spacing: 0pt)
      set text(font: TT.display-font, fill: white)
      text(size: 9pt, weight: "bold", tracking: 0.3em, fill: c-high, if label != none { label } else { "" })
      v(7mm)
      rect(width: 14mm, height: 1.6pt, fill: c-high, stroke: none)
      v(7mm)
      // 어절 단위 줄바꿈(한글 음절 사이에서 끊기지 않게) — body 는 문자열이 아닌 content 라 keep-words 가 안 먹는다
      show regex("\S+"): it => box(it)
      text(size: 21pt, weight: "bold", tracking: -0.02em, body)
    }))
  })
}

// ---- 실습 프롬프트 패널 (::: tip 제목 / 각 줄 = 한 문단). 긴 프롬프트는 쪽을 넘긴다 -------
#let prompt-panel-body(title, body) = {
    set par(spacing: 0.8em, leading: 0.95em, first-line-indent: 0em, justify: false)   // KoPub 행 상자가 작아 행간을 넉넉히
    set text(font: TT.sans-font, size: 9pt, fill: TT.ink)
    if title != none {
      box(baseline: 0.05em, rect(width: 2.3mm, height: 2.3mm, fill: c-brand))
      h(2mm)
      text(size: 8.5pt, weight: "bold", fill: c-deep, tracking: 0.02em, title)
      v(3.5pt)
    }
    body
}

// 위아래 여백은 context 밖의 약한 간격으로 — context 안 block 의 above/below 는 면 경계에서
// 소거되지 않고 다음 면 머리로 넘어가 장 머리를 36pt 내려앉혔다(v4 실측).
#let prompt-panel(title, body) = {
  v(grid-pitch, weak: true)
  context {
    let inner = prompt-panel-body(title, body)
    // 판면 높이의 45%(≈78mm) 이하면 한 면에 통째로 — 짧은 패널이 두 면에 걸쳐 쪼개지지 않게
    let h = measure(block(width: 118mm - 20pt, inner)).height
    block(
      width: 100%, breakable: h > meta.at("panel_keep_mm", default: 78) * 1mm, fill: c-panel, radius: 3pt,
      inset: (x: 10pt, top: 7pt, bottom: 8pt), stroke: (left: 2.5pt + c-brand),
      above: 0pt, below: grid-pitch, inner)
  }
  // 패널 아래 여백은 블록 below 로 준다 — 뒤 문단엔 1행, 뒤 중제목엔 h2-above 가 이긴다.
  // (외부 v() 로 주면 중제목 위 여백이 그 값으로 덮여 23pt 로 좁아지고, 아예 없으면 뒤 문단이 3pt 로 붙었다)
}
// ---- 특별 선물 카드 (::: warn 제목 / 본문 + assets/qr.png). 카드 뒤에서 개면 ----------
#let gift-card(title, body) = {
  // 책 끝 부속 면: 장(heading·북마크)이 아니므로 차례 행과 러닝푸터는 <bf-ch> 메타데이터로만 싣는다.
  let t = TT
  let head-title = meta.at("gift_head", default: "전자책 구매자 특별 선물")   // 종이책 병행 도서는 book.json gift_head 로 바꾼다
  pagebreak(weak: true)
  [#metadata((kind: "chapter", title: head-title, label: none, num: none, chip: none)) <bf-ch>]
  block(width: 100%, breakable: false, fill: c-pale, radius: 3mm, inset: (x: 9mm, top: 8mm, bottom: 12mm), {
    set par(first-line-indent: 0em, justify: false, spacing: 0.9em, leading: 0.7em)
    set text(font: TT.sans-font, size: 10.5pt, fill: TT.ink)
    // 면 제목은 카드 안 첫 줄 — 카드가 면 맨 위에서 시작해야 앞 면이 '다음 면 통짜 블록' 밀림으로 판정된다
    text(size: 8pt, weight: "bold", tracking: 0.22em, fill: c-deep, "GIFT")
    h(3mm)
    text(size: 12.5pt, weight: "bold", fill: t.ink, tracking: -0.02em, head-title)
    v(3mm)
    line(length: 100%, stroke: 0.6pt + c-brand)
    v(10mm)
    align(center, {
      if title != none {
        text(size: 17pt, weight: "bold", fill: c-brand, tracking: -0.02em, title)
        v(4mm)
      }
      body
      v(5mm)
      image("../../assets/qr.png", width: 42mm)   // 스캔 편의 + 단독 면 카드 높이 확보
    })
  })
}

// ---- ::: lead (빈 블록) = 이 자리에서 개면 — 앞부속 단독 면(저자 소개) 뒤에 쓴다 -----------------
#let bf-lead(body) = { body; pagebreak(weak: true) }

// ---- ::: cols = 소급수 참고문헌 블록(한 단, 8.6pt) — 목록이 긴 장의 참고자료를 줄여 싣는다 --------
// 2026-12-07 복구: GPT6-Astra 2권 v3(2026-11-13 조판) 실측값(글자 8.6pt, 줄 9.65pt, 항목 사이 11.15pt)에 맞춤.
#let bf-cols(body) = {
  set text(size: 8.6pt)
  set par(leading: 0.624em, spacing: 0.797em, first-line-indent: 0em)
  v(2.05pt)
  body
}

// ---- 표 열 배분: 열별 최대 자연 폭(한 줄 기준)을 12~64mm 로 잘라 fr 가중치로 --------------
// 열 수가 많은 표(6열 이상)는 글자·안쪽 여백을 줄인다. 열 폭 하한 = 그 열에서 가장 긴 낱말(띄어쓰기
// 단위) 폭 — 한글 낱말이 음절 중간에서 끊겨 "브랜/드"처럼 되는 것을 막는다(2026-09-26 GEO 책).
#let tbl-wide = 6
#let tbl-size(ncol) = if ncol >= tbl-wide { 7.6pt } else { 8.4pt }
#let tbl-inset(ncol) = if ncol >= tbl-wide { (x: 3.6pt, y: 4.4pt) } else { (x: 6pt, y: 5pt) }
#let bf-tbl-rebalance(it) = context {
  let ncol = it.columns.len()
  let size = tbl-size(ncol)
  let pad = 2 * tbl-inset(ncol).x + 1mm
  // 빈 칸(양식 표)은 기입할 높이를 남긴다
  let fill-empty(c) = if c == [] or c == [ ] { box(height: 4.6mm) } else { c }
  let kids = it.children.map(k => if k.func() == table.header {
    table.header(..k.children.map(fill-empty)) } else { fill-empty(k) })
  let flat = ()
  for k in kids {
    if k.func() == table.header { flat += k.children } else { flat.push(k) }
  }
  let w = (0pt,) * ncol
  let wmin = (0pt,) * ncol
  for (i, c) in flat.enumerate() {
    let body = if c.func() == table.cell { c.body } else { c }
    let col = calc.rem(i, ncol)
    let m = measure(text(font: TT.sans-font, size: size, body)).width
    w.at(col) = calc.max(w.at(col), m)
    let bold = calc.quo(i, ncol) == 0
    // 하한 = 가장 긴 '줄바꿈 단위' 폭 — 띄어쓰기와 가운뎃점·빗금 뒤에서 끊을 수 있다(아래 show regex 와 같은 단위)
    for word in plain-text(body).split(regex("[ ]|(?:[·/])")) {
      let mw = measure(text(font: TT.sans-font, size: size, weight: if bold { "bold" } else { "medium" }, word)).width
      wmin.at(col) = calc.max(wmin.at(col), mw)
    }
  }
  // 배분: 각 열에 하한(가장 긴 어절)을 먼저 주고, 남는 폭은 "한 줄로 펼친 폭 − 하한"에 비례해 나눈다.
  // 모두 한 줄에 들어가면 자연 폭 비례. (예전: 자연 폭을 64mm 로 잘라 비례 → 긴 열끼리 폭이 같아져 꼬리 줄이 생김)
  let floor = if ncol >= tbl-wide { 8mm } else { 12mm }
  let tw = TT.trim.w - TT.margin.left - TT.margin.right
  let base = range(ncol).map(j => calc.max(floor, wmin.at(j) + pad))
  let nat = range(ncol).map(j => calc.max(base.at(j), w.at(j) + pad + 2mm))
  let ws = if nat.sum() <= tw { nat } else if base.sum() > tw {
    // 하한 합이 판면보다 넓으면(띄어쓰기 없는 긴 어절이 많은 표) 첫 열(항목 이름)은 하한을 지키고
    // 나머지 열만 비례로 줄인다 — 모두 줄이면 첫 열이 "주요/데이/터"처럼 음절로 쪼개졌다(표 5-6)
    let rest = base.slice(1).sum()
    (base.at(0),) + base.slice(1).map(x => x * ((tw - base.at(0)) / rest))
  } else {
    let extra = tw - base.sum()
    let want = range(ncol).map(j => nat.at(j) - base.at(j)).sum()
    range(ncol).map(j => base.at(j) + if want > 0pt and extra > 0pt {
      extra * ((nat.at(j) - base.at(j)) / want) } else { 0pt })
  }
  table(columns: ws.map(x => (x / 1mm) * 1fr), inset: tbl-inset(ncol), ..kids)
}

// ---- 마스터 래퍼: base.book()에서 표지·속표지·목차·러닝푸터 교체 -----------------------
#let book(meta: (:), tokens: (:), cover: none, toc: true, toc-title: "차례",
          toc-cols: 1, front: none, body) = {
  let t = merged(tokens)

  set document(title: meta.at("title", default: "무제"), author: meta.at("author", default: "bookforge"))
  set page(
    width: t.trim.w, height: t.trim.h,
    margin: (top: t.margin.top, bottom: t.margin.bottom, left: t.margin.left, right: t.margin.right),
    fill: t.paper,
    // 러닝푸터: 장 라벨(CHAPTER NN · 제목) muted + 쪽번호 Bold brand.
    // 홀·짝을 거울상으로 둔다 — 홀수쪽(오른쪽 면)은 오른쪽 끝에 제목·쪽번호, 짝수쪽(왼쪽 면)은
    // 왼쪽 끝에 쪽번호·제목. 펼치면 쪽번호 둘이 바깥쪽에 온다(2026-10-12 이신우 지시로 뒤집음).
    // pn 은 본문 1쪽에서 1로 되감긴 인쇄 쪽번호라(counter(page).update(1)) 독자가 보는 숫자와 홀짝이 같다.
    footer: context {
      let pn = counter(page).get().first()
      let prev = query(selector(<bf-ch>).before(here()))
      set text(font: t.sans-font, size: 7.5pt, fill: t.muted, tracking: 0.04em)
      // opener_to 로 생긴 빈 면(앞 장 끝 면 다음, 장 시작 면 앞)에는 꼬리말 없음
      let here-p = here().page()
      let is-blank = (query(<bf-chend>).any(m => m.location().page() == here-p - 1)
        and query(<bf-ch>).any(m => m.location().page() == here-p + 1))
      if prev.len() > 0 and not is-blank {
        let v = prev.last().value
        let chap = if ko-chapters and v.chip != none {
          text(weight: "bold", fill: t.brand, v.chip); h(2mm); strip-ch(v.title)
        } else {
          if v.label != none {
            text(weight: "bold", fill: t.brand, v.label)
            if v.num != none { h(1.2mm); text(weight: "bold", fill: t.brand, numpad(v.num)) }
            h(2mm)
          }
          v.title
        }
        let page-no = text(size: 8pt, weight: "bold", fill: t.brand,
                           number-width: "tabular", str(pn))
        if calc.odd(pn) { h(1fr); chap; h(2.6mm); page-no }
        else            { page-no; h(2.6mm); chap; h(1fr) }
      }
      // 첫 장 이전(저자 소개 등 앞부속)은 쪽번호를 싣지 않는다
    },
    header: none,
  )
  set text(font: t.body-font, size: t.body-size, weight: "medium", fill: t.ink, lang: "ko", region: "KR")
  set text(costs: (orphan: 100%, widow: 100%, runt: 200%))
  // 원고 따옴표를 그대로(곧은따옴표 ' " 를 둥근따옴표로 바꾸지 않음 — 원문 무수정, 복사용 프롬프트 보존)
  set smartquote(enabled: false)
  // KoPub 에 없는 체크 상자(☐ U+2610)는 그려서 넣는다(대체 서체 없이 — 2026-10-11 공저 2장 빈칸버전)
  show "☐": box(width: 0.78em, height: 0.78em, baseline: 0.08em, stroke: 0.6pt + t.ink, radius: 0.08em)
  // 문단 간격 = 행간 + 격자 N행(book.json "para_spacing_rows", 기본 1행). 1~2줄짜리 짧은 문단이 많은
  // 원고는 1행이면 면이 성기다(G8-STRETCH) → 0.5행 안팎으로 줄인다.
  set par(justify: true, leading: t.body-leading,
          spacing: t.body-leading + meta.at("para_spacing_rows", default: 1.0) * grid-pitch)

  // 중제목 여백은 제목 블록 자신의 above/below 로 준다 — 약한 v() 는 앞 문단 간격과 겹칠 때
  // 작은 쪽으로 정리돼 실측 15pt(문단 간격 31pt 의 절반)로 붙어 보였다(2026-09-25 실측).
  show heading.where(level: 2): it => block(sticky: true, above: h2-above, below: h2-below,
    text(font: t.sans-font, size: t.heading2-size, weight: "bold", fill: t.brand, tracking: -0.02em, it.body))
  show heading.where(level: 3): it => block(sticky: true, above: h3-above, below: h3-below, {
      box(baseline: -0.12em, circle(radius: 2.2pt, fill: t.brand))
      h(6pt)
      text(font: t.sans-font, size: t.heading3-size, weight: "bold", fill: c-deep, it.body)
    })
  // 공저: #### = 상자 밖 굵은 라벨 문단(assemble.py sticky_labels) — 본문 굵은 글자, 다음 블록과 붙음, 차례·북마크 제외
  show heading.where(level: 4): it => block(sticky: true, above: 1.0 * grid-pitch, below: 0.5 * grid-pitch,
    text(font: t.body-font, size: t.body-size, weight: "bold", fill: t.ink, it.body))
  show heading.where(level: 4): set heading(outlined: false, bookmarked: false)
  set heading(numbering: none)

  show quote.where(block: true): it => block(
    inset: (left: 1.2em, y: 0.3em),
    stroke: (left: 2pt + t.brand.transparentize(50%)),
    text(fill: t.ink.transparentize(15%), it.body))
  set list(marker: ([•], [–]), indent: 0.5em)
  set enum(indent: 0.5em)
  show list: set text(font: t.sans-font, size: 9.2pt)
  show enum: set text(font: t.sans-font, size: 9.2pt)
  show raw.where(block: true): it => block(
    width: 100%, fill: luma(247), radius: 4pt, inset: 9pt, breakable: true,
    { set par(leading: 0.75em, justify: false); text(font: code-font, size: 8pt, it) })
  show raw.where(block: false): it => box(fill: luma(243), radius: 2pt, inset: (x: 3pt, y: 1pt), text(font: code-font, size: 0.92em, it))
  // book.json "table_style": "banded" — 남색 머리 행(흰 글자) + 줄무늬 행 + 아래 마감 괘선.
  // 기본(plain)은 옅은 머리 행 + 가는 괘선(종전 모양).
  let banded = meta.at("table_style", default: "plain") == "banded"
  set table(
    stroke: if banded {
      (x, y) => (top: if y == 0 { 0.9pt + c-brand } else { 0pt },
                 bottom: if y == 0 { 0pt } else { 0.3pt + c-rule })
    } else {
      (x, y) => if y == 0 { (bottom: 0.5pt + c-brand) } else { (bottom: 0.3pt + c-rule) }
    },
    inset: (x: 6pt, y: 5pt),
  )
  show table: it => {
    set text(size: tbl-size(it.columns.len()), font: t.sans-font, costs: (runt: 400%))
    set par(justify: false, leading: 0.62em, linebreaks: "optimized")
    // 표 칸은 어절 단위로만 줄을 바꾼다("가져/간다"처럼 음절 중간에서 끊지 않음). 열 폭 하한이
    // 가장 긴 어절 폭이라 칸 밖으로 넘치지 않는다.
    // "고객명·기업명·문의일·상담"처럼 띄어쓰기 없이 가운뎃점·빗금으로 이은 긴 덩어리는 통째로 묶으면
    // 열 폭을 넘쳐 음절 중간("상/담")에서 끊겼다(2026-10-11 표 5-6) → 가운뎃점·빗금 뒤에서도 끊을 수 있게 단위를 나눈다
    show regex("[^\s·/]+[·/]?|[·/]"): w => box(w)
    it
  }
  // md2typ 는 모든 열을 1fr 로 내보낸다 — 열 내용의 자연 폭을 재서 비례 배분(짧은 열 좁게, 긴 열 넓게).
  // 재구성된 표는 columns 가 1fr 이 아니므로 다시 걸리지 않는다(열 수 제한 없음 — 6·7열 표도 배분).
  show table: it => if it.columns.len() > 1 and it.columns.all(c => c == 1fr) { bf-tbl-rebalance(it) } else { it }
  show table.cell.where(y: 0): it => if banded {
    text(weight: "bold", fill: white, it) } else { text(weight: "bold", fill: c-deep, it) }
  set table(fill: if banded {
    (x, y) => if y == 0 { c-brand } else if calc.even(y) { c-panel } else { none }
  } else { (x, y) => if y == 0 { c-pale } else { none } })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => block(width: 100%, align(left, it))
  // 긴 URL(공백 없는 라틴)은 줄을 넘지 못하고 판면 밖으로 삐져나간다 → "/" 뒤에 줄바꿈 기회
  show link: it => {
    if it.body.has("text") and it.body.text.contains("/") and not it.body.text.contains(sym.zws) {
      link(it.dest, it.body.text.replace("/", "/" + sym.zws).replace(".", "." + sym.zws))
    } else { text(fill: t.brand, it) }
  }

  let pn-mode = meta.at("page_numbering", default: none)
  if cover != none { cover }
  // pod: 표지를 따로 인쇄하므로 속표지가 1쪽 — 종이책 PDF 쪽 = 인쇄 쪽번호
  if pn-mode == "pod" { counter(page).update(1) }
  a5-title-page(meta, t)
  // layout coauthor-basic(2026-12-19): 저자 소개 카드 면을 속표지와 차례 사이에 — build.py 가 front 로 넘긴다
  if front != none { pagebreak(weak: true); front; pagebreak(weak: true) }
  if toc { a5-toc(meta, t, title: toc-title) }
  if pn-mode == none { counter(page).update(1) }

  body
}

// ---- baked helpers for converter output ------------------------------------
// ---- 저자 프로필 카드 (::: quote — 저자 소개 전용): 단독 면이므로 급수·행간을 키워 면을 채운다 ----
// 카드 안 구획: 이름(첫 문단) 뒤와 연락처(이메일·블로그·홈페이지로 시작하는 첫 문단) 앞에 여백을 더 준다
// — 문단 간격이 모두 같으면 이름·약력·연락처가 한 덩어리로 보인다(2026-09-26 이신우 요청).
#let card-gap = 1.3em
#let contact-re = regex("^(이메일|메일|E-?mail|e-?mail|블로그|홈페이지|웹사이트|연락처)")
#let author-sections(body) = {
  if not body.has("children") { return body }
  let groups = ((),)
  for c in body.children {
    if c.func() == parbreak { groups.push(()) } else { groups.at(-1).push(c) }
  }
  groups = groups.filter(g => plain-text(g.join()).trim() != "")
  let contact = groups.position(g => plain-text(g.join()).trim().match(contact-re) != none)
  for (i, g) in groups.enumerate() {
    if i > 0 { parbreak() }
    if i == 1 or (contact != none and i == contact and i > 1) { v(card-gap) }
    g.join()
  }
}

// 공저 카드: 사진은 머리(이름 옆)로 올리고 약력은 판면 폭 전체 — 약력이 길면 급수를 한 단계씩 낮춰 한 면에 맞춘다
#let author-card-inner(body, cs) = {
  let big = cs >= 10pt
  set par(spacing: if big { 1.6em } else if cs >= 8.6pt { 1.1em } else { 0.85em }, leading: if big { 1.0em } else { 0.72em },
          first-line-indent: 0em, justify: false)
  set text(font: TT.sans-font, size: cs, fill: TT.ink)
  show list: set text(size: cs)   // 전역 목록 급수(9.2pt)가 카드 급수 조정을 막지 않게
  author-sections(body)
}
#let author-card-box(body, name: none, avail: 128mm) = context {
  let w = TT.trim.w - TT.margin.left - TT.margin.right - 16mm
  let base = meta.at("author_card_size", default: 10.5)
  // 0.1pt 단위로 줄여 상자에 들어가는 가장 큰 급수(상자 안쪽 = avail − 1mm − 위아래 여백 14mm, 측정값이 실제보다 3mm 남짓 커서 기준은 avail − 12mm — 실측 2026-10-11)
  // — 0.4pt 단위일 때 긴 약력이 7.4pt 로 떨어지며 상자 아래 50pt 가 비었다(2026-10-11 황인정 카드)
  let sizes = range(0, 21).map(k => base - k * 0.1)
  let cs = sizes.last() * 1pt
  for s in sizes {
    if measure(block(width: w, author-card-inner(body, s * 1pt))).height <= avail - 12mm { cs = s * 1pt; break }
  }
  // 상자 높이는 약력 길이와 상관없이 판면 끝까지 — 저자 여섯 면의 상자 크기를 통일(2026-10-11 이신우 요청)
  block(width: 100%, height: avail - 1mm, breakable: false, fill: c-pale, radius: 3mm,
    inset: (x: 8mm, y: 7mm), above: 0pt, below: 0pt, author-card-inner(body, cs))
}

// 저자 소개는 장이 아닌 앞부속 면: 표제를 카드가 직접 그리고, 카드 뒤에서 개면한 뒤 본문 쪽번호를 1로 시작한다.
// ---- 머리말(::: pull 머리말 → quote 로 내려온다): 앞부속 면. 제목이 "이름 | 맡은 장" 꼴이 아니고 머리말·서문이면 이 면으로.
// 2026-12-07 복구: GPT6-Astra 2권 v3(2026-11-13 조판) 실측 — 표지 글자 8.5pt, 제목 16.5pt, 본문 9.8pt·줄 20.55pt·문단 사이 한 줄.
#let preface-page(title, body) = {
  {
    block(width: 100%, above: 0pt, below: 0pt, {
      set par(justify: false, first-line-indent: 0em, spacing: 0pt)
      text(font: TT.display-font, size: 8.5pt, weight: "bold", tracking: 0.286em, fill: c-deep, "PREFACE")
      v(27.2pt)
      text(font: TT.display-font, size: 16.5pt, weight: "bold", fill: TT.ink, plain-text(title))
      v(24.7pt)
    })
    set text(font: TT.sans-font, size: 9.8pt, fill: TT.ink)
    // book.json "preface_spacing"(pt): 서문이 한 면을 조금 넘길 때 문단 사이를 줄인다(없으면 종전 36.19pt)
    set par(justify: true, first-line-indent: 0em, leading: 15.64pt, spacing: meta.at("preface_spacing", default: 36.19) * 1pt)
    body
  }
  pagebreak(weak: true)
}

// ---- 저자 소개 면 '프로필' 디자인 (book.json "author_card_style": "profile" 일 때만. 기본은 아래 상자형 카드 그대로)
// 2026-12-08 GPT6-Astra 4권: 임수진 저자가 낸 소개 면 디자인을 A5 로 옮김 — 금색 AUTHOR 머리, 큰 제목, 왼쪽 사진,
// 이름·직함 두 줄, 금색 세로줄이 붙은 소개 글, 줄로 나눈 약력. 카드 본문 구조: 첫 문단 = 직함(줄바꿈으로 두 줄),
// 그 뒤 문단 = 소개 글, "약력" 문단 = 이름표(그리지 않고 디자인이 대신 찍음), 목록 = 약력 줄.
#let pf-gold = rgb("#b0803f")
#let pf-gold-text = rgb("#876024")   // 작은 글자용: 원래 금색은 흰 바탕 대비 3.5 라 4.5 이상으로 낮춤
#let pf-rule = rgb("#dee4e9")
#let pf-teal = rgb("#20656d")
#let pf-serif = ("Noto Serif KR", "KoPubWorldDotum")
#let author-profile(name, role, photo, body) = context {
  let W = TT.trim.w - TT.margin.left - TT.margin.right
  let H = TT.trim.h - TT.margin.top - TT.margin.bottom
  let kids = if body.has("children") { body.children } else { (body,) }
  let items = kids.filter(c => c.func() == list.item).map(c => c.body)
  let groups = ((),)
  for c in kids {
    if c.func() == list.item { continue }
    if c.func() == parbreak { groups.push(()) } else { groups.at(-1).push(c) }
  }
  groups = groups.filter(g => plain-text(g.join()).trim() not in ("", "약력"))
  let r1 = none
  let r2 = none
  let bio = ()
  if groups.len() > 0 {
    let g = groups.at(0)
    let k = g.position(c => c.func() == linebreak)
    if k != none { r1 = g.slice(0, k).join(); r2 = g.slice(k + 1).join() } else { r1 = g.join() }
    bio = groups.slice(1).map(g => g.join())
  }
  let rm = if role != none { role.match(regex("^(제?[0-9]+장|부록\s*[A-Z])")) } else { none }
  let tag = if rm != none { rm.text + " 집필" } else { role }
  let hr = block(width: 100%, height: 0.6pt, fill: pf-rule, above: 0pt, below: 0pt)
  let head = {
    set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
    text(font: TT.sans-font, size: 7pt, weight: "medium", tracking: 0.34em, fill: pf-gold-text, "AUTHOR")
    v(4.4mm)
    text(font: pf-serif, size: 19pt, weight: "bold", fill: c-deep, "저자 소개")
    v(6.5mm)
    hr
    v(8mm)
  }
  let ident = {
    set par(justify: false, first-line-indent: 0em, leading: 0.55em, spacing: 0pt)
    text(font: pf-serif, size: 16pt, weight: "bold", fill: c-deep, name)
    if tag != none { h(3mm); text(font: TT.sans-font, size: 7pt, weight: "bold", tracking: 0.12em, fill: rgb("#5b6a78"), tag) }
    if r1 != none { v(5.5mm); text(font: TT.sans-font, size: 8.6pt, weight: "bold", fill: pf-teal, r1) }
    if r2 != none { v(2.8mm); text(font: TT.sans-font, size: 8pt, weight: "medium", fill: rgb("#5b6a78"), r2) }
  }
  let biobox(s) = if bio.len() == 0 { none } else {
    block(width: 100%, stroke: (left: 1.3pt + pf-gold), inset: (left: 4.5mm, y: 0.6mm), above: 0pt, below: 0pt, {
      set text(font: pf-serif, size: s, weight: "regular", fill: rgb("#2f3b47"))
      set par(justify: true, first-line-indent: 0em, leading: 0.82em, spacing: 1.25em)
      bio.join(parbreak())
    })
  }
  // 사진 칸 32×39mm: 가장 작은 저자 사진(377×484px)도 300dpi 가까이 나오는 크기(36×44mm 에서는 266dpi)
  let pw = 32mm
  let ph = 39mm
  let pic = if photo != none { box(clip: true, image("../../assets/" + photo, width: pw, height: ph, fit: "cover")) } else { none }
  let side-w = if photo != none { W - pw - 8mm } else { W }
  let rows(pad) = {
    set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
    text(font: TT.sans-font, size: 7.4pt, weight: "bold", tracking: 0.5em, fill: c-deep, "약력")
    v(4.6mm)
    hr
    for it in items {
      block(width: 100%, above: 0pt, below: 0pt, inset: (y: pad), breakable: false,
        grid(columns: (2.2mm, 1fr), column-gutter: 4mm, align: (left + horizon, left + horizon),
          rect(width: 2.2mm, height: 2.2mm, fill: pf-gold),
          { set par(justify: false, first-line-indent: 0em, leading: 0.6em)
            text(font: TT.sans-font, size: 8.6pt, weight: "medium", fill: rgb("#33404c"), it) }))
      hr
    }
  }
  // 소개 글이 사진 옆 칸에 들어가면 옆에, 길면 사진·이름 아래 판면 폭 전체로 내린다
  let compose(s, pad, side) = {
    head
    if side {
      grid(columns: if pic != none { (pw, 1fr) } else { (1fr,) }, column-gutter: 8mm, align: left + top,
        ..(if pic != none { (pic,) } else { () }),
        { v(1.5mm); ident; if bio.len() > 0 { v(6.5mm); biobox(s) } })
    } else {
      grid(columns: if pic != none { (pw, 1fr) } else { (1fr,) }, column-gutter: 8mm, align: (left + top, left + horizon),
        ..(if pic != none { (pic,) } else { () }), ident)
      v(7mm)
      biobox(s)
    }
    if items.len() > 0 { v(9mm); rows(pad) }
  }
  let side = measure(block(width: side-w, { ident; if bio.len() > 0 { v(6.5mm); biobox(8.8pt) } })).height <= ph + 14mm
  let pick = none
  for s in (8.8, 8.6, 8.4, 8.2, 8.0, 7.8, 7.6, 7.4) {
    for p in (4.4, 3.8, 3.2, 2.6, 2.1, 1.7, 1.4) {
      if pick == none and measure(block(width: W, compose(s * 1pt, p * 1mm, side))).height <= H - 1mm { pick = (s, p) }
    }
  }
  if pick == none { pick = (7.4, 1.4) }
  block(width: 100%, above: 0pt, below: 0pt, compose(pick.at(0) * 1pt, pick.at(1) * 1mm, side))
}

#let author-card(title, body) = {
  if title != none and plain-text(title).trim() in ("머리말", "서문") { return preface-page(title, body) }
  if title != none and meta.at("author_card_style", default: "box") == "profile" {
    let ps = plain-text(title).split(" | ")
    let nm = ps.at(0).trim()
    let ph = meta.at("author_photos", default: (:)).at(nm, default: meta.at("author_photo", default: none))
    return { author-profile(nm, if ps.len() > 1 { ps.slice(1).join(" | ").trim() } else { none }, ph, body); pagebreak(weak: true) }
  }
  // 공저 카드 제목 = "이름 | 맡은 장" (예: "정현정 | 제1장 CEO가 알아야 할 GPT-6 Astra")
  let parts = if title != none { plain-text(title).split(" | ") } else { () }
  let name = if parts.len() > 0 { parts.at(0).trim() } else { none }
  let role = if parts.len() > 1 { parts.slice(1).join(" | ").trim() } else { none }
  let photo = meta.at("author_photos", default: (:)).at(if name == none { "" } else { name },
    default: meta.at("author_photo", default: none))
  let head-h = if photo != none { 36mm } else { 22mm }
  if title != none {
    block(width: 100%, height: head-h, breakable: false, above: 0pt, below: 4mm, {
      set par(justify: false, first-line-indent: 0em, leading: 0.45em, spacing: 0pt)
      grid(columns: (1fr, auto), column-gutter: 2.5mm, align: (left + horizon, right + horizon),
        rect(width: 100%, height: 1.6pt, fill: c-brand),
        text(font: TT.display-font, size: 7.3pt, weight: "bold", tracking: 0.2em, fill: c-deep, "AUTHOR"))
      v(4mm)
      grid(columns: (1fr, if photo != none { 24mm } else { 0mm }), column-gutter: 5mm,
        align: (left + bottom, right + top), {
          if role != none {
            // 맡은 장은 번호만("제1장 집필") — 장 제목 전문을 쓰면 qc 가 이 면을 차례로 오인한다(G14-A)
            let rm = role.match(regex("^(제?[0-9]+장|부록\s*[A-Z])"))
            text(font: TT.sans-font, size: 8.6pt, weight: "bold", fill: c-brand, tracking: 0.04em,
              if rm != none { rm.text + " 집필" } else { role })
            v(3mm)
          }
          text(font: TT.display-font, size: 16pt, weight: "bold", fill: TT.ink, tracking: 0.04em, name)
        },
        if photo != none { box(clip: true, radius: 1.5mm,
          image("../../assets/" + photo, width: 24mm, height: 28mm, fit: "cover")) })
    })
  }
  author-card-box(body, name: name,
    avail: TT.trim.h - TT.margin.top - TT.margin.bottom - head-h - 4mm)
  pagebreak(weak: true)
}

#let bf-callout(kind: "info", title: none, body) = {
  if kind == "info" { part-band(title, body) }
  else if kind == "quote" { author-card(title, body) }
  else if kind == "tip" { prompt-panel(title, body) }
  else if kind == "warn" { gift-card(title, body) }
  else if kind == "figin" { block(breakable: false, above: 0.9em, below: 0.6em, image("../../assets/" + (if type(title) == str { title } else { title.text }), width: 100%)) }   // 부동하지 않는 그림(본문 순서 유지) — ::: figin 파일명
  else if kind == "tight" { set par(spacing: 0.55em); body }   // 참고문헌처럼 짧은 항목 묶음: 문단 사이만 좁힘(글자 불변)
  else if kind == "left" { set par(justify: false, linebreaks: "optimized"); set text(costs: (runt: 2000%)); body }   // 긴 파일명·주소 문단: 양쪽 맞춤 끔(글자 불변)
  else { callout(kind: kind, title: title, t: TT, body) }
}
#let bf-stat(value, label) = stat(value, label, t: TT)
// book.json "fig_inline": true 이면 그림을 띄우지 않고 원고 자리에 그대로 둔다(그림 뒤에 번호 설명이 이어지는 화면 그림용, 2026-11-28).
#let bf-fig(path, caption: none, source: none, width: 100%) = if meta.at("fig_inline", default: false) {
  block(width: 100%, breakable: false, above: grid-pitch, below: grid-pitch, align(center, {
    image(path, width: width)
    if caption != none {
      v(1.6mm, weak: true)
      text(font: TT.sans-font, size: 7.5pt, weight: "light", fill: TT.ink, {
        [▲ ]
        caption
        if source != none { linebreak(); text(size: 7pt, fill: TT.muted)[출처 : #source] }
      })
    }
  }))
} else { bookfig(path, caption: caption, source: source, width: width, t: TT) }
// 표 위아래 = 격자 1행(문단·패널과 같은 리듬)
// 짧은 표(판면 높이의 55% 이하)는 쪼개지 않는다 — 면 끝에 머리 행 + 한두 행만 남고 나머지가
// 다음 면으로 넘어가는 모양을 막는다(2026-09-26 GEO 책). 긴 표는 쪼개되 머리 행이 반복된다.
#let bf-tbl(caption: none, source: none, body) = context {
  let tw = TT.trim.w - TT.margin.left - TT.margin.right
  let h = measure(body, width: tw).height
  let keep = h <= meta.at("table_keep_ratio", default: 0.55) * (TT.trim.h - TT.margin.top - TT.margin.bottom)
  // 공저: 표 번호는 원고 캡션에 이미 있다("표 4-9 …") — 자동 번호를 붙이지 않고, 앞의 "표 N-M"만 강조색으로
  block(width: 100%, above: grid-pitch, below: grid-pitch, breakable: not keep, {
    if caption != none {
      let s = plain-text(caption)
      let m = s.match(regex("^(표\\s*[0-9A-Z]+-[0-9]+\\.?)\\s*"))
      block(sticky: true, below: 2mm, {
        set par(justify: false, first-line-indent: 0em)
        if m != none {
          text(font: TT.sans-font, size: 8.5pt, weight: "bold", fill: TT.brand, m.captures.at(0))
          box(width: 0.6em)
          text(font: TT.sans-font, size: 8.5pt, fill: TT.ink, s.slice(m.end))
        } else {
          text(font: TT.sans-font, size: 8.5pt, weight: "bold", fill: TT.ink, caption)
        }
      })
    }
    body
  })
}
