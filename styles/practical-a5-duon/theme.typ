// bookforge style: practical-a5-duon — (2026-11-24 재구성: 2026-11-22 교정본 PDF 를 기준으로 practical-a5 bfb64f5 판에서 다시 만듦)
// 바탕: practical-a5 — practical 팩의 A5(148×210) 파생.
// 차이: 런인(run-in) 장 머리(장마다 개면하지 않음) · 파트 밴드(::: info) · 실습 프롬프트 패널(::: tip)
//       · 특별선물 카드(::: warn) · 다면 흐름 목차 · 사용자 표지 이미지(assets/cover.png) 풀블리드.
// This file is snapshotted into <book>/typeset/_style/ next to base.typ + meta.json.
#import "base.typ": *
#let code-font = ("KoPubWorldDotum",)

#let meta = json("meta.json")

#let theme-tokens = default-tokens + (
  trim: (w: 148mm, h: 210mm),
  margin: (top: 19mm, bottom: 17mm, left: 16mm, right: 14mm),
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
// book.json "strip_chapter_prefix": true → 장 머리·차례·꼬리말에서 제목 앞 "N장 "을 뗀다(북마크는 원문 제목)
#let strip-ch(title) = if meta.at("strip_chapter_prefix", default: false) {
  title.replace(regex("^[0-9]+장\\.?\\s+"), "") } else { title }
#let ch-info(title) = {
  let m = title.match(regex("^([0-9]+)장\\.?\\s"))   // "1장 제목"과 "1장. 제목" 둘 다
  if m != none {
    let n = int(m.captures.at(0))
    // book.json "chip_jang": true → 장 머리 번호를 "01" 대신 "1장"으로
    return (label: "CHAPTER", num: n, chip: if meta.at("chip_jang", default: false) { str(n) + "장" } else { numpad(n) })
  }
  let a = title.match(regex("^부록\\s*([0-9]+)"))
  if a != none {
    return (label: "APPENDIX", num: int(a.captures.at(0)), chip: none)
  }
  if title.starts-with("프롤로그") { return (label: "PROLOGUE", num: none, chip: none) }
  if title.starts-with("에필로그") { return (label: "EPILOGUE", num: none, chip: none) }
  if title.starts-with("부록") { return (label: "APPENDIX", num: none, chip: none) }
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
    text(size: 24pt, weight: "bold", fill: t.ink, tracking: -0.02em, keep-words(meta.title))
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
        columns: (9mm, 1fr, 10mm), column-gutter: 2.2mm,
        align: (left + top, left + top, right + top),
        if val.chip != none {
          box(inset: (y: 0.2mm), text(font: t.sans-font, size: 9pt, weight: "bold", fill: c-brand,
            number-width: "tabular", val.chip))
        } else {
          box(inset: (top: 1.3mm), rect(width: 3mm, height: 0.8pt, fill: c-rule))
        },
        text(font: t.sans-font, size: 10pt, weight: "medium", fill: t.ink, val.title),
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

// ---- 두온 2단 차례(book.json "toc_depth": 2): 장 띠(번호 칩·제목·쪽) + 절 행(네모·점선·쪽), 정확히 두 면 --------
// 2026-11-24 재구성: 2026-11-22 교정본 PDF 실측값으로 다시 만든 것이다(원본 스타일 파일은 다른 PC에 있음).
#let duon-toc-ch(it, t) = {
  let val = it.value
  let pno = counter(page).at(it.location()).first()
  let has = val.chip != none
  link(it.location(), block(width: 100%, height: if has { 23pt } else { 18pt }, fill: c-pale, radius: 3pt,
    inset: (left: 6.2pt, right: 6.2pt), breakable: false, above: 0pt, below: 0pt,
    grid(columns: (40.3pt, 1fr, auto), rows: (100%,),
      align: (left + horizon, left + horizon, right + horizon),
      if has {
        box(width: 34pt, height: 9.9pt, fill: c-brand, radius: 2pt,
          align(center + horizon, text(font: t.sans-font, size: 7.4pt, weight: "bold", fill: white, val.chip)))
      } else { [] },
      text(font: t.sans-font, size: 9.8pt, weight: "bold", fill: c-deep, strip-ch(val.title)),
      text(font: t.sans-font, size: 10pt, weight: "bold", fill: t.brand, number-width: "tabular", str(pno)))))
}
#let duon-toc-sec(it, t) = {
  let pno = counter(page).at(it.location()).first()
  link(it.location(), block(width: 100%, breakable: false, above: 0pt, below: 0pt, inset: (right: 6.2pt),
    grid(columns: (44.8pt, auto, 1fr, 27.2pt),
      align: (left + horizon, left + horizon, left + horizon, right + horizon),
      pad(left: 13.6pt, move(dy: -2.4pt, rect(width: 3.66pt, height: 3.66pt, fill: c-brand))),
      text(font: t.sans-font, size: 8.5pt, weight: "medium", fill: t.ink, it.body),
      pad(left: 4.6pt, move(dy: -0.45pt, line(length: 100%,
        stroke: (paint: rgb("#bfc2c3"), thickness: 0.6pt, dash: (0.6pt, 2pt))))),
      text(font: t.sans-font, size: 8.4pt, fill: t.muted, number-width: "tabular", str(pno)))))
}
// 면 나눔: 장 경계 가운데 두 면 분량이 가장 비슷한 곳(1면은 표제 몫을 더한다). book.json "toc_break_before"(장 제목 앞머리)로 덮어쓴다.
#let duon-toc-split(items) = {
  let force = meta.at("toc_break_before", default: none)
  let w = items.map(it => if it.func() == metadata { 2.4 } else { 1.0 })
  let total = w.sum()
  let best = 0
  let bd = none
  for (i, it) in items.enumerate() {
    if it.func() == metadata and i > 0 {
      if force != none and it.value.title.starts-with(force) { return i }
      let a = w.slice(0, i).sum() + 7.0
      let d = calc.abs(a - (total - w.slice(0, i).sum()))
      if bd == none or d < bd { bd = d; best = i }
    }
  }
  best
}
#let duon-toc-column(items, t, height) = block(width: 100%, height: height, breakable: false, {
  set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
  show link: it => it
  for (i, it) in items.enumerate() {
    let ch = it.func() == metadata
    if i > 0 {
            if ch { v(2.6fr) } else { v(5.1pt); v(1fr) }
    }
    if ch { duon-toc-ch(it, t) } else { duon-toc-sec(it, t) }
  }
})
#let duon-toc-rule(h) = {
  rect(width: 100%, height: h, fill: c-brand)
  place(top + left, rect(width: 26mm, height: h, fill: c-high))
}
#let a5-toc-duon(meta, t, title: "차례") = {
  let body-h = t.trim.h - t.margin.top - t.margin.bottom
  let head-h = 33mm
  let head2-h = 31.11pt
  let sel = selector(<bf-ch>).or(heading.where(level: 2))
  page(header: none, footer: none, context {
    let items = query(sel)
    let k = duon-toc-split(items)
    set par(justify: false, first-line-indent: 0em)
    block(height: head-h, width: 100%, below: 0pt, {
      place(top + left, text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.26em,
        fill: c-deep, "CONTENTS"))
      place(top + left, dy: 6.5mm, text(font: t.display-font, size: 23pt, weight: "bold",
        tracking: -0.03em, fill: t.ink, top-edge: "cap-height", title))
      place(top + right, dy: 34.6pt, text(font: t.sans-font, size: 7.2pt, fill: t.muted, meta.title))
      place(top + left, dy: 24mm, block(width: 100%, duon-toc-rule(1.6pt)))
    })
    duon-toc-column(items.slice(0, k), t, body-h - head-h)
  })
  page(header: none, footer: none, context {
    let items = query(sel)
    let k = duon-toc-split(items)
    set par(justify: false, first-line-indent: 0em)
    block(height: head2-h, width: 100%, below: 0pt, {
      place(top + left, text(font: t.sans-font, size: 7pt, weight: "bold", tracking: 0.26em,
        fill: c-deep, "CONTENTS"))
      place(top + left, dy: 13pt, block(width: 100%, duon-toc-rule(0.8pt)))
    })
    duon-toc-column(items.slice(k), t, body-h - head2-h)
  })
}

#let a5-toc(meta, t, title: "차례") = {
  if meta.at("toc_depth", default: 1) == 2 { return a5-toc-duon(meta, t, title: title) }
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
  // 위 간격은 블록 밖의 비-weak v — 머리가 다음 쪽으로 밀리면 간격은 앞 쪽 꼬리에 남고
  // 머리는 판면 상단에 앉는다(블록 above/weak v 는 밀린 블록과 함께 이동해 G7-FRAME 드리프트를 만든다).
  v(1.2 * grid-pitch, weak: true)   // 면 중간 장 머리 위 여백(면 맨 위에서는 약한 간격이라 소거)
  block(width: 100%, sticky: true, breakable: false, above: 0pt, below: 0pt, {
    // 북마크·목차용 숨은 제목은 흐름 밖(place)에 — 흐름 안에 두면 heading 의 위아래 간격(≈36pt)이
    // 보이지 않게 남아 모든 장 머리 위에 빈 띠를 만든다(v4 실측).
    place(top + left, hide(heading(level: 1, outlined: true, bookmarked: true, title)))
    [#metadata((kind: "chapter", title: title, label: info.label, num: info.num, chip: info.chip)) <bf-ch>]
    set par(justify: false, first-line-indent: 0em, leading: 0.45em, spacing: 0pt)
    set text(font: t.display-font)
    let label-txt = if info.label != none {
      info.label + (if info.num != none { " " + numpad(info.num) } else { "" })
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
        block(inset: (top: 0.5mm), text(size: 12.5pt, weight: "bold", fill: t.ink, tracking: -0.02em, keep-words(strip-ch(title)))))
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
    place(top + left, rect(width: 148mm, height: 106mm, fill: c-brand, stroke: none))
    place(top + left, dy: 104mm, rect(width: 148mm, height: 106mm, fill: c-brand, stroke: none))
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
      v(3pt)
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
      width: 100%, breakable: h > 78mm, fill: c-panel, radius: 3pt,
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
  let head-title = "전자책 구매자 특별 선물"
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

// ---- 표 열 배분: 열별 최대 자연 폭(한 줄 기준)을 12~64mm 로 잘라 fr 가중치로 --------------
#let bf-tbl-rebalance(it) = context {
  let ncol = it.columns.len()
  let kids = it.children
  let flat = ()
  for k in kids {
    if k.func() == table.header { flat += k.children } else { flat.push(k) }
  }
  let w = (0pt,) * ncol
  for (i, c) in flat.enumerate() {
    let body = if c.func() == table.cell { c.body } else { c }
    let m = measure(text(font: TT.sans-font, size: 8.4pt, body)).width
    let col = calc.rem(i, ncol)
    w.at(col) = calc.max(w.at(col), m)
  }
  let ws = w.map(x => calc.max(12mm, calc.min(x + 5mm, 64mm)))
  table(columns: ws.map(x => (x / 1mm) * 1fr), ..kids)
}

// ---- 마스터 래퍼: base.book()에서 표지·속표지·목차·러닝푸터 교체 -----------------------
#let book(meta: (:), tokens: (:), cover: none, toc: true, toc-title: "차례",
          toc-cols: 1, body) = {
  let t = merged(tokens)

  set document(title: meta.at("title", default: "무제"), author: meta.at("author", default: "bookforge"))
  set page(
    width: t.trim.w, height: t.trim.h,
    margin: (top: t.margin.top, bottom: t.margin.bottom, left: t.margin.left, right: t.margin.right),
    fill: t.paper,
    // 러닝푸터: 좌 = 장 라벨(CHAPTER NN · 제목) muted / 우 = 쪽번호 Bold brand.
    footer: context {
      let pn = counter(page).get().first()
      let prev = query(selector(<bf-ch>).before(here()))
      set text(font: t.sans-font, size: 7.5pt, fill: t.muted, tracking: 0.04em)
      if prev.len() > 0 {
        let v = prev.last().value
        let chap = {
          if v.label != none {
            text(weight: "bold", fill: t.brand, v.label)
            if v.num != none { h(1.2mm); text(weight: "bold", fill: t.brand, numpad(v.num)) }
            h(2mm)
          }
          strip-ch(v.title)
        }
        let page-no = text(size: 8pt, weight: "bold", fill: t.brand, number-width: "tabular", str(pn))
        // book.json "footer_outer": true → 두온 고정 규칙(홀수쪽 오른쪽 정렬·짝수쪽 왼쪽 정렬, 쪽번호가 펼친 면의 바깥쪽).
        // 없으면 2026-11-22 교정본과 같은 고정 배치(장 이름 왼쪽, 쪽번호 오른쪽).
        if meta.at("footer_outer", default: false) {
          if calc.odd(pn) { h(1fr); chap; h(2.6mm); page-no } else { page-no; h(2.6mm); chap; h(1fr) }
        } else { chap; h(1fr); page-no }
      }
      // 첫 장 이전(저자 소개 등 앞부속)은 쪽번호를 싣지 않는다
    },
    header: none,
  )
  set text(font: t.body-font, size: t.body-size, weight: "medium", fill: t.ink, lang: "ko", region: "KR")
  set text(costs: (orphan: 100%, widow: 100%, runt: 200%))
  set par(justify: true, leading: t.body-leading, spacing: t.body-leading + meta.at("para_air", default: 1.0) * grid-pitch)

  // 중제목 여백은 제목 블록 자신의 above/below 로 준다 — 약한 v() 는 앞 문단 간격과 겹칠 때
  // 작은 쪽으로 정리돼 실측 15pt(문단 간격 31pt 의 절반)로 붙어 보였다(2026-09-25 실측).
  show heading.where(level: 2): it => block(sticky: true, above: h2-above, below: h2-below,
    text(font: t.sans-font, size: t.heading2-size, weight: "bold", fill: t.brand, tracking: -0.02em, it.body))
  show heading.where(level: 3): it => block(sticky: true, above: h3-above, below: h3-below, {
      box(baseline: -0.12em, circle(radius: 2.2pt, fill: t.brand))
      h(6pt)
      text(font: t.sans-font, size: t.heading3-size, weight: "bold", fill: c-deep, it.body)
    })
  set heading(numbering: none)
  // 체크 상자: 원고의 "☐" 글자를 그린 네모로(글꼴에 따라 빠지거나 크기가 달라지는 것을 막는다)
  show "☐": box(width: 0.778em, height: 0.778em, baseline: 0.024em, move(dy: 0.056em, rect(width: 0.778em, height: 0.778em, stroke: 0.6pt + t.ink)))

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
    text(font: code-font, size: 8pt, it))
  show raw.where(block: false): it => box(fill: luma(243), radius: 2pt, inset: (x: 3pt, y: 1pt), text(font: code-font, size: 0.92em, it))
  set table(
    stroke: (x, y) => if y == 0 { (bottom: 0.5pt + c-brand) } else { (bottom: 0.3pt + c-rule) },
    inset: (x: 6pt, y: 5pt),
  )
  show table: it => {
    set text(size: 8.4pt, font: t.sans-font)
    it
  }
  // 쓰는 줄: 모든 칸이 빈 표 줄(양식의 빈 줄)은 손으로 적을 높이(4.6mm)를 준다. 첫 칸에 높이 상자를 넣으면
  // 그 줄은 더 이상 "모두 빈 줄"이 아니므로 이 규칙이 다시 걸리지 않는다. 글자가 있는 줄은 건드리지 않는다.
  show table: it => {
    let n = it.columns.len()
    let empty(c) = { let b = if c.func() == table.cell { c.body } else { c }; b == [] or b == [ ] }
    let head = it.children.filter(k => k.func() == table.header)
    let cells = it.children.filter(k => k.func() != table.header)
    let rows = range(calc.quo(cells.len(), n)).map(r => cells.slice(r * n, (r + 1) * n))
    if n == 0 or not rows.any(r => r.all(empty)) { return it }
    let out = ()
    for r in rows {
      if r.all(empty) { out.push(box(height: 4.6mm)); out += r.slice(1) } else { out += r }
    }
    table(columns: it.columns, ..head, ..out)
  }
  // md2typ 는 모든 열을 1fr 로 내보낸다 — 열 내용의 자연 폭을 재서 비례 배분(짧은 열 좁게, 긴 열 넓게).
  // where 선택자는 (1fr,)*n 표만 잡으므로 재구성된 표(다른 columns)에는 다시 걸리지 않는다.
  show table.where(columns: (1fr, 1fr)): bf-tbl-rebalance
  show table.where(columns: (1fr, 1fr, 1fr)): bf-tbl-rebalance
  show table.where(columns: (1fr, 1fr, 1fr, 1fr)): bf-tbl-rebalance
  show table.where(columns: (1fr, 1fr, 1fr, 1fr, 1fr)): bf-tbl-rebalance
  show table.cell.where(y: 0): it => text(weight: "bold", fill: c-deep, it)
  set table(fill: (x, y) => if y == 0 { c-pale } else { none })
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: it => block(width: 100%, align(left, it))
  show link: it => text(fill: t.brand, it)

  if cover != none { cover }
  a5-title-page(meta, t)
  if toc { a5-toc(meta, t, title: toc-title) }
  counter(page).update(1)

  body
}

// ---- baked helpers for converter output ------------------------------------
// ---- 저자 프로필 카드 (::: quote — 저자 소개 전용): 단독 면이므로 급수·행간을 키워 면을 채운다 ----
#let author-card-box(body) = block(
  width: 100%, breakable: false, fill: c-pale, radius: 3mm,
  inset: (x: 9mm, y: 9mm), above: grid-pitch, below: 1.5 * grid-pitch, {
    set par(spacing: 1.6em, leading: 1.0em, first-line-indent: 0em, justify: false)
    set text(font: TT.sans-font, size: 10.5pt, fill: TT.ink)
    rect(width: 12mm, height: 1.4pt, fill: c-brand)
    v(4mm)
    // assets/author.png(또는 .jpg)가 있으면 오른쪽 위에 저자 사진
    let photo = meta.at("author_photo", default: none)
    if photo != none {
      grid(columns: (1fr, 27mm), column-gutter: 5mm, align: (left + top, right + top),
        body, image("../../assets/" + photo, width: 27mm))
    } else { body }
  })

// 저자 소개는 장이 아닌 앞부속 면: 표제를 카드가 직접 그리고, 카드 뒤에서 개면한 뒤 본문 쪽번호를 1로 시작한다.
#let author-card(title, body) = {
  if title != none {
    block(width: 100%, breakable: false, below: 1.2 * grid-pitch, {
      set par(justify: false, first-line-indent: 0em, leading: 0.45em, spacing: 0pt)
      grid(columns: (1fr, auto), column-gutter: 2.5mm, align: (left + horizon, right + horizon),
        rect(width: 100%, height: 1.6pt, fill: c-brand),
        text(font: TT.display-font, size: 7.3pt, weight: "bold", tracking: 0.2em, fill: c-deep, "PROFILE"))
      v(4mm)
      text(font: TT.display-font, size: 13.5pt, weight: "bold", fill: TT.ink, tracking: -0.02em, title)
    })
  }
  author-card-box(body)
  pagebreak(weak: true)
  counter(page).update(1)
}

#let bf-callout(kind: "info", title: none, body) = {
  if kind == "info" { part-band(title, body) }
  else if kind == "quote" { author-card(title, body) }
  else if kind == "tip" { prompt-panel(title, body) }
  else if kind == "warn" { gift-card(title, body) }
  else { callout(kind: kind, title: title, t: TT, body) }
}
#let bf-stat(value, label) = stat(value, label, t: TT)
#let bf-fig(path, caption: none, source: none, width: 100%) = bookfig(path, caption: caption, source: source, width: width, t: TT)
// 표 위아래 = 격자 1행(문단·패널과 같은 리듬)
#let bf-tbl(caption: none, source: none, body) = block(width: 100%, above: grid-pitch, below: grid-pitch, breakable: true, bf-tbl-base(caption: caption, source: source, t: TT,
    label-fmt: (n, m) => if chapter-state.get().title.starts-with("부록") { "표 부록-" + str(m) } else { "표 " + str(n) + "-" + str(m) },
    body))
