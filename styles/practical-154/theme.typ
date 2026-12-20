// bookforge style: practical-154 — practical-a5 의 154×210 파생(판형 폭 고정값을 trim 파생으로).
// 쪽번호: 인쇄 쪽번호 = PDF 쪽(표지=1), 표지·속표지·차례는 번호 없이 세고 저자 소개부터 표시(2026-10-03 결정).
// 차이: 런인(run-in) 장 머리(장마다 개면하지 않음) · 파트 밴드(::: info) · 실습 프롬프트 패널(::: tip)
//       · 특별선물 카드(::: warn) · 다면 흐름 목차 · 사용자 표지 이미지(assets/cover.png) 풀블리드.
// This file is snapshotted into <book>/typeset/_style/ next to base.typ + meta.json.
#import "base.typ": *
#let code-font = ("KoPubWorldDotum",)

#let meta = json("meta.json")

#let theme-tokens = default-tokens + (
  trim: (w: 154mm, h: 216mm),
  margin: (top: 22mm, bottom: 20mm, left: 17mm, right: 15mm),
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
#let h2-above = 2.2 * grid-pitch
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
// 속표지·차례 색(book.json "front_matter": {bg, ink, accent, mark, rule, muted}) — 표지 디자인에 맞출 때만, 없으면 기존 색
#let fm-cfg = meta.at("front_matter", default: (:))
#let fm-col(k, d) = if k in fm-cfg { rgb(fm-cfg.at(k)) } else { d }
#let fm-bg = if "bg" in fm-cfg { rgb(fm-cfg.bg) } else { none }
#let fm-ink = fm-col("ink", TT.ink)
#let fm-accent = fm-col("accent", c-brand)
#let fm-deep = fm-col("accent", c-deep)
#let fm-mark = fm-col("mark", c-brand)
#let fm-rule = fm-col("rule", c-rule)
#let fm-muted = fm-col("muted", TT.muted)
#let fm-numbers = fm-col("ink", c-deep)
#let fm-headrule = fm-col("ink", c-brand)
#let fm-sub = fm-col("subtitle", fm-deep)

// ---- 장 머리 정보: 제목 문자열은 그대로 두고 라벨·번호만 파생한다 --------------
#let ko-chapters = meta.at("chapter_numbering", default: "numeric") == "korean"
// 칩이 번호를 대신 보여 줄 때 제목 앞의 "N장 "·"제N장 "은 표시에서만 뗀다(차례 행에는 칩과 한 줄이라 원문 그대로 읽힘)
#let strip-ch(title) = title.replace(regex("^제?[0-9]+장\\s+"), "")
#let ch-info(title) = {
  let m = title.match(regex("^제?([0-9]+)장\\s"))
  if m != none {
    let n = int(m.captures.at(0))
    // book.json "chapter_numbering": "korean" → 번호 칩을 "01" 대신 "1장"으로(차례·장 머리·머리글 통일)
    return (label: "CHAPTER", num: n, chip: if ko-chapters { str(n) + "장" } else { numpad(n) })
  }
  let a = title.match(regex("^부록\\s*([0-9]+)"))
  if a != none {
    return (label: "APPENDIX", num: int(a.captures.at(0)), chip: none)
  }
  if title == "서문" { return (label: "PREFACE", num: none, chip: none) }
  if title.contains("법과 정책을 읽는 법") { return (label: "BEFORE READING", num: none, chip: none) }
  if title == "맺음말" { return (label: "EPILOGUE", num: none, chip: none) }
  if title.starts-with("사용한 1차 자료") { return (label: "SOURCES", num: none, chip: none) }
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
        box(width: TT.trim.w - 32mm, text(size: 34pt, weight: "bold", tracking: -0.03em, keep-words(meta.title))))
      place(top + left, dx: 16mm, dy: 120mm,
        box(width: TT.trim.w - 32mm, text(size: 12pt, weight: "medium", meta.at("subtitle", default: ""))))
      place(bottom + left, dx: 16mm, dy: -18mm, text(size: 10pt, weight: "bold", meta.at("author", default: "")))
    }
  })
}

// book.json "no_cover": true → 표지 면 없이 속표지가 1쪽(POD 내지: 표지는 따로 인쇄)
#let make-cover(meta) = if meta.at("no_cover", default: false) { none } else { cover-image(meta) }

// ---- 속표지 --------------------------------------------------------------------
#let a5-title-page(meta, t) = {
  page(header: none, footer: none, fill: fm-bg, {
    set par(justify: false, first-line-indent: 0em)
    set text(font: t.display-font)
    v(20%)
    rect(width: 14mm, height: 1.2pt, fill: fm-mark)
    v(5mm)
    // 표지와 같은 줄 나눔(book.json cover.title_lines, "|" 는 표지 강조 표시라 뗀다)이 있으면 그대로
    let tl = meta.at("cover", default: (:)).at("title_lines", default: none)
    text(size: 24pt, weight: "bold", fill: fm-ink, tracking: -0.02em,
      if tl != none { tl.map(x => keep-words(x.replace("|", ""))).join(linebreak()) } else { keep-words(meta.title) })
    if "subtitle" in meta and meta.subtitle != none {
      v(1.1em)
      text(size: 11pt, weight: "medium", fill: fm-sub, keep-words(meta.subtitle))
    }
    v(1fr)
    set text(size: 9.5pt, fill: fm-ink)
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
    if "supervisor" in c { rows += row("감수", c.supervisor) }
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
        box(fill: fm-accent, radius: 1.2mm, inset: (x: 2.2mm, y: 1.3mm),
          text(font: t.sans-font, size: 7.3pt, weight: "bold", tracking: 0.16em, fill: white, val.label)),
        text(font: t.sans-font, size: 10.5pt, weight: "bold", fill: fm-accent, val.title))
      v(1.8mm)
      line(length: 100%, stroke: 0.5pt + fm-accent.transparentize(55%))
    })
  } else {
    let pno = counter(page).at(it.location()).first()
    block(width: 100%, breakable: false, above: 0pt, below: 0pt,
      link(it.location(), grid(
        columns: (if ko-chapters { 11mm } else { 9mm }, 1fr, 10mm), column-gutter: 2.2mm,
        align: (left + top, left + top, right + top),
        if val.chip != none {
          box(inset: (y: 0.2mm), text(font: t.sans-font, size: 9pt, weight: "bold", fill: fm-accent,
            number-width: "tabular", val.chip))
        } else {
          box(inset: (top: 1.3mm), rect(width: 3mm, height: 0.8pt, fill: fm-rule))
        },
        text(font: t.sans-font, size: 10pt, weight: "medium", fill: fm-ink,
          if ko-chapters and val.chip != none { strip-ch(val.title) } else { val.title }),
        text(font: t.sans-font, size: 10pt, weight: "bold", fill: fm-numbers,
          number-width: "tabular", str(pno)))))
  }
}

// 한 면 분량: 행 사이를 1fr(부 앞은 2.2fr)로 나눠 주어진 높이를 위아래 꽉 채운다
#let toc-column(items, t, height) = block(width: 100%, height: height, breakable: false, {
  set par(justify: false, first-line-indent: 0em, leading: 0.55em, spacing: 0pt)
  show link: it => text(fill: fm-ink, it)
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
      columns: (if ko-chapters { 11mm } else { 9mm }, 1fr, 10mm), column-gutter: 2.2mm,
      align: (left + top, left + top, right + top),
      [],
      text(font: t.sans-font, size: 8.6pt, weight: "medium", fill: fm-ink.transparentize(18%), it.body),
      text(font: t.sans-font, size: 8.6pt, fill: fm-muted, number-width: "tabular", str(pno)))))
}

#let a5-toc-deep(meta, t, title: "차례") = page(header: none, footer: none, fill: fm-bg, {
  set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
  block(height: 33mm, width: 100%, below: 0pt, {
    place(top + left, text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.26em,
      fill: fm-deep, "CONTENTS"))
    place(top + left, dy: 6.5mm, text(font: t.display-font, size: 23pt, weight: "bold",
      tracking: -0.03em, fill: fm-ink, top-edge: "cap-height", title))
    place(top + left, dy: 24mm, rect(width: 100%, height: 1.6pt, fill: fm-headrule))
  })
  context {
    show link: it => text(fill: fm-ink, it)
    let items = query(selector(<bf-ch>).or(heading.where(level: 2)))
    let first = true
    // book.json "toc_gap_scale"(기본 1): 행 간격 배율 · "toc_break_before"(장 제목): 그 장 앞에서 면을 나눠 두 면을 고르게
    let gs = meta.at("toc_gap_scale", default: 1.0)
    let brk = meta.at("toc_break_before", default: none)
    for it in items {
      if it.func() == metadata {
        let at-break = brk != none and it.value.title == brk
        if at-break { pagebreak(); first = true }
        // 장 행과 그 첫 절 행은 떨어지지 않게(sticky)
        block(sticky: true, above: if first { 0pt } else { 5.2mm * gs }, below: 2.2mm * gs, toc-row(it, t))
        first = false
      } else {
        block(above: 0pt, below: 1.9mm * gs, toc-sec-row(it, t))
      }
    }
  }
})

// ---- 2단 차례 · 정확히 두 면 꽉 채움(book.json "toc_fill": true, toc_depth 2 와 함께) -------------
// 장 묶음(장 행 + 절 행)을 두 면에 나눠 싣고, 묶음 사이를 1fr 로 벌려 판면 위아래를 채운다.
// 면 나눔은 두 면 분량이 가장 비슷한 장 경계(1면은 표제 몫을 더함). "toc_break_before"(장 제목)로 덮어쓸 수 있다.
#let toc-groups(items) = {
  let gs = ()
  for it in items {
    if it.func() == metadata { gs.push((ch: it, secs: ())) }
    else if gs.len() > 0 { let g = gs.pop(); g.secs.push(it); gs.push(g) }
  }
  gs
}
#let toc-fill-group(g, t) = {
  let cv = g.ch.value
  let cols = (13mm, 1fr, 9mm)
  let num(loc, size, weight, fill) = text(font: t.sans-font, size: size, weight: weight, fill: fill,
    number-width: "tabular", str(counter(page).at(loc).first()))
  block(width: 100%, breakable: false, above: 0pt, below: 0pt, {
    link(g.ch.location(), grid(columns: cols, column-gutter: 2mm, align: (left + horizon, left + horizon, right + horizon),
      if cv.chip != none {
        box(fill: fm-accent, radius: 1mm, inset: (x: 1.7mm, y: 1.2mm),
          text(font: t.sans-font, size: 8.4pt, weight: "bold", fill: white, number-width: "tabular", cv.chip))
      } else { rect(width: 7mm, height: 1.6pt, fill: fm-mark, stroke: none) },
      text(font: t.sans-font, size: 11pt, weight: "bold", fill: fm-ink, tracking: -0.02em,
        if ko-chapters and cv.chip != none { strip-ch(cv.title) } else { cv.title }),
      num(g.ch.location(), 10.5pt, "bold", fm-numbers)))
    for s in g.secs {
      v(2.9mm)
      link(s.location(), grid(columns: cols, column-gutter: 2mm, align: (left + bottom, left + bottom, right + bottom),
        [],
        text(font: t.sans-font, size: 9.2pt, weight: "medium", fill: fm-ink.transparentize(12%), {
          s.body
        }),
        num(s.location(), 9.2pt, "regular", fm-muted)))
    }
  })
}
#let toc-fill-page(gs, t, height) = block(width: 100%, height: height, breakable: false, {
  set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
  show link: it => text(fill: fm-ink, it)
  for (i, g) in gs.enumerate() {
    if i > 0 {
      v(1fr)
      line(length: 100%, stroke: 0.5pt + fm-rule)
      v(1fr)
    }
    toc-fill-group(g, t)
  }
})
#let toc-fill-split(gs, brk) = {
  if brk != none {
    for (i, g) in gs.enumerate() { if g.ch.value.title == brk { return i } }
  }
  let w = gs.map(g => 2.2 + 1.0 * g.secs.len())
  let total = w.sum()
  let best = 1
  let bd = none
  for i in range(1, gs.len()) {
    let a = w.slice(0, i).sum() + 7.0
    let d = calc.abs(a - (total - w.slice(0, i).sum()))
    if bd == none or d < bd { bd = d; best = i }
  }
  best
}
#let a5-toc-fill(meta, t, title: "차례") = {
  let body-h = t.trim.h - t.margin.top - t.margin.bottom
  let head-h = 36mm
  let groups() = toc-groups(query(selector(<bf-ch>).or(heading.where(level: 2))))
  let brk = meta.at("toc_break_before", default: none)
  page(header: none, footer: none, fill: fm-bg, context {
    let gs = groups()
    let k = toc-fill-split(gs, brk)
    block(height: head-h, width: 100%, below: 0pt, {
      place(top + left, text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.26em,
        fill: fm-deep, "CONTENTS"))
      place(top + left, dy: 6.5mm, text(font: t.display-font, size: 23pt, weight: "bold",
        tracking: -0.03em, fill: fm-ink, top-edge: "cap-height", title))
      place(top + right, dy: 7mm, rect(width: 14mm, height: 1.6pt, fill: fm-mark, stroke: none))
      place(top + left, dy: 24mm, rect(width: 100%, height: 1.6pt, fill: fm-headrule))
    })
    toc-fill-page(gs.slice(0, k), t, body-h - head-h)
  })
  page(header: none, footer: none, fill: fm-bg, context {
    let gs = groups()
    let k = toc-fill-split(gs, brk)
    block(height: 8mm, width: 100%, below: 0pt, {
      place(top + left, rect(width: 100%, height: 1.6pt, fill: fm-headrule))
    })
    toc-fill-page(gs.slice(k), t, body-h - 8mm)
  })
}

// ---- 면 수 자동 차례(book.json "toc_pages": "auto", solo-basic 기본, 2026-12-19) ----------------
// 한 면에 들어가면 한 면, 넘치면 두 면, 그래도 넘치면 세 면(그 이상도 같은 방식)으로 늘린다.
// 각 행의 실제 높이를 재서 최소 간격(toc-auto-min)으로 면 수를 정하고, 여러 면이면 면별 채움이
// 가장 고르게 되는 곳에서 나눈다. 행 간격은 면을 채우되 toc-auto-max 를 넘기지 않는다(위 정렬).
#let toc-auto-min = 3.6mm
#let toc-auto-max = 8mm
#let toc-auto-w(it) = if it.value.kind == "part" { 2.2 } else { 1.0 }
// 한 면 분량의 필요 높이(최소 간격 기준)
#let toc-auto-need(hs, ws, a, b) = {
  let s = hs.slice(a, b).sum(default: 0pt)
  if b - a > 1 { s += ws.slice(a + 1, b).sum() * toc-auto-min }
  s
}
// 면 나눔 경계 목록(끝 포함)을 고른다: 면 수 p 를 1부터 늘려 모든 면이 들어가는 가장 고른 나눔
#let toc-auto-split(hs, ws, caps) = {
  let n = hs.len()
  let cap(i) = caps.at(calc.min(i, caps.len() - 1))
  // 경계 후보를 재귀로 훑는다(항목 수십 개·면 1~3개라 충분히 빠르다)
  let search(start, page, p) = {
    if page == p - 1 {
      let need = toc-auto-need(hs, ws, start, n)
      if need <= cap(page) { return ((n,), need / cap(page), need / cap(page)) }
      return none
    }
    let best = none
    for b in range(start + 1, n) {
      let need = toc-auto-need(hs, ws, start, b)
      if need > cap(page) { break }
      let rest = search(b, page + 1, p)
      if rest != none {
        let r = need / cap(page)
        let (bs, lo, hi) = rest
        let cand = ((b,) + bs, calc.min(lo, r), calc.max(hi, r))
        if best == none or (cand.at(2) - cand.at(1)) < (best.at(2) - best.at(1)) { best = cand }
      }
    }
    best
  }
  for p in range(1, n + 1) {
    let r = search(0, 0, p)
    if r != none { return r.at(0) }
  }
  (n,)
}
#let toc-auto-column(items, hs, ws, t, height) = block(width: 100%, height: height, breakable: false, {
  set par(justify: false, first-line-indent: 0em, leading: 0.55em, spacing: 0pt)
  show link: it => text(fill: fm-ink, it)
  let wsum = ws.slice(1).sum(default: 0)
  let u = if wsum > 0 { calc.min((height - hs.sum()) / wsum, toc-auto-max) } else { 0pt }
  for (i, it) in items.enumerate() {
    if i > 0 { v(ws.at(i) * u) }
    toc-row(it, t)
  }
})
#let a5-toc-auto(meta, t, title: "차례") = {
  let body-h = t.trim.h - t.margin.top - t.margin.bottom
  let body-w = t.trim.w - t.margin.left - t.margin.right
  let head-h = 33mm
  context {
    let items = query(selector(<bf-part>).or(<bf-ch>))
    let hs = items.map(it => measure(width: body-w, {
      set par(justify: false, first-line-indent: 0em, leading: 0.55em, spacing: 0pt)
      toc-row(it, t)
    }).height)
    let ws = items.map(toc-auto-w)
    let caps = (body-h - head-h, body-h)
    let ends = toc-auto-split(hs, ws, caps)
    let start = 0
    for (pi, e) in ends.enumerate() {
      let h = if pi == 0 { body-h - head-h } else { body-h }
      page(header: none, footer: none, fill: fm-bg, {
        set par(justify: false, first-line-indent: 0em)
        if pi == 0 {
          block(height: head-h, width: 100%, below: 0pt, {
            place(top + left, text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.26em,
              fill: fm-deep, "CONTENTS"))
            place(top + left, dy: 6.5mm, text(font: t.display-font, size: 23pt, weight: "bold",
              tracking: -0.03em, fill: fm-ink, top-edge: "cap-height", title))
            place(top + left, dy: 24mm, rect(width: 100%, height: 1.6pt, fill: fm-headrule))
          })
        }
        toc-auto-column(items.slice(start, e), hs.slice(start, e), ws.slice(start, e), t, h)
      })
      start = e
    }
  }
}

#let a5-toc(meta, t, title: "차례") = {
  if meta.at("toc_depth", default: 1) == 2 and meta.at("toc_fill", default: false) { return a5-toc-fill(meta, t, title: title) }
  if meta.at("toc_depth", default: 1) == 2 { return a5-toc-deep(meta, t, title: title) }
  if meta.at("toc_pages", default: if meta.at("layout", default: none) == "solo-basic" { "auto" } else { 2 }) == "auto" {
    return a5-toc-auto(meta, t, title: title)
  }
  let body-h = t.trim.h - t.margin.top - t.margin.bottom
  let head-h = 33mm
  page(header: none, footer: none, fill: fm-bg, context {
    let items = query(selector(<bf-part>).or(<bf-ch>))
    let k = toc-split(items)
    set par(justify: false, first-line-indent: 0em)
    // 표제 블록은 고정 좌표로(흐름 배치는 23pt 표제의 행 상자 때문에 괘선이 글자에 붙었다)
    block(height: head-h, width: 100%, below: 0pt, {
      place(top + left, text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.26em,
        fill: fm-deep, "CONTENTS"))
      place(top + left, dy: 6.5mm, text(font: t.display-font, size: 23pt, weight: "bold",
        tracking: -0.03em, fill: fm-ink, top-edge: "cap-height", title))
      place(top + left, dy: 24mm, rect(width: 100%, height: 1.6pt, fill: fm-headrule))
    })
    toc-column(items.slice(0, k), t, body-h - head-h)
  })
  page(header: none, footer: none, fill: fm-bg, context {
    let items = query(selector(<bf-part>).or(<bf-ch>))
    let k = toc-split(items)
    toc-column(items.slice(k), t, body-h)
  })
}

// ---- 런인 장 머리: 개면 없이 본문 흐름 안에 앉는다. 실제 level-1 heading(북마크·러닝)은 숨김 --
// 결속 단위(머리 + 첫 소제목 + 본문 2행)가 클수록 앞 면 꼬리가 짧아진다(G7-TAIL reach ≥ 0.70
// ⇔ 단위 ≤ 52mm). 그래서 파트는 별도 밴드가 아니라 머리 안의 한 줄 스트립으로 앉히고 간격을 죈다.
#let part-state = state("bf-part-pending", none)
// 참고 자료 장(사용한 1차 자료)은 작은 급수·좁은 간격으로
#let refs-state = state("bf-refs", false)

// ---- 장표지(book.json "chapter_cover": true): 번호 장의 단독 면 — 표지 색(front_matter)으로 전면을 깔고
// 큰 장 번호·제목·그 장의 절 목록을 싣는다. 쪽번호·러닝푸터는 없다(<bf-chcover> 로 푸터가 비운다).
// 숨은 제목·<bf-ch> 표지가 이 면에 있어 차례·북마크의 장 쪽번호는 장표지 면이다.
#let cv-bg = if fm-bg != none { fm-bg } else { c-panel }
#let chapter-cover(info, title, t) = {
  let fw = t.trim.w
  let fh = t.trim.h
  let bw = fw - t.margin.left - t.margin.right
  place(top + left, dx: -t.margin.left, dy: -t.margin.top, rect(width: fw, height: fh, fill: cv-bg, stroke: none))
  place(top + left, hide(heading(level: 1, outlined: true, bookmarked: true, title)))
  [#metadata((kind: "chapter", title: title, label: info.label, num: info.num, chip: info.chip)) <bf-ch>]
  [#metadata(info.num) <bf-chcover>]
  set par(justify: false, first-line-indent: 0em, leading: 0.5em, spacing: 0pt)
  place(top + left, dy: 34mm, block(width: bw, {
    text(font: t.sans-font, size: 8pt, weight: "bold", tracking: 0.3em, fill: fm-deep, "CHAPTER")
    v(5mm)
    text(font: t.display-font, size: 54pt, weight: "bold", fill: fm-accent, tracking: -0.04em,
      top-edge: "ascender", bottom-edge: "baseline", if info.chip != none { info.chip } else { numpad(info.num) })
    v(7mm)
    rect(width: 14mm, height: 1.6pt, fill: fm-mark, stroke: none)
    v(7mm)
    block(width: 96mm, text(font: t.display-font, size: 19pt, weight: "bold", fill: fm-ink,
      tracking: -0.03em, keep-words(strip-ch(title))))
  }))
  // 아래: 이 장의 절 목록(다음 장표지 앞까지의 == 제목)
  place(bottom + left, dy: -4mm, block(width: bw, context {
    let pg = here().page()
    let nxt = query(selector(<bf-ch>).after(here())).filter(m => m.location().page() > pg)
    let stop = if nxt.len() > 0 { nxt.first().location().page() } else { 100000 }
    let hs = query(heading.where(level: 2).after(here())).filter(h => h.location().page() < stop)
    if hs.len() == 0 { return }
    line(length: 100%, stroke: 0.6pt + fm-ink.transparentize(30%))
    v(5mm)
    set text(font: t.sans-font, fill: fm-ink)
    for (i, h) in hs.enumerate() {
      if i > 0 { v(3.4mm) }
      grid(columns: (4mm, 1fr), align: (left + horizon, left + horizon),
        circle(radius: 1.1mm, fill: fm-mark, stroke: none),
        text(size: 9.6pt, weight: "medium", h.body))
    }
  }))
  pagebreak()
}

#let bf-chapter(title, summary: none) = {
  let t = TT
  // book.json "chapter_newpage": true → 장마다 새 면에서, 위 2행 비우고 시작(종이책 에세이).
  // 개면은 state 갱신보다 먼저 — 갱신이 흐름에 남아 weak 개면이 빈 면을 만든다
  let newpage = meta.at("chapter_newpage", default: false)
  if newpage { pagebreak(weak: true) }
  // book.json "chapter_recto": true → 장은 홀수(오른쪽) 면에서만 시작(2026-10-19 이신우 지시).
  // 짝수 면에 떨어지면 그 면을 빈 면(<bf-blank>, 쪽번호·러닝푸터 없음)으로 넘긴다
  // (context 안의 pagebreak 는 무시되므로 to: "odd" 로 넘기고, 빈 면은 앞뒤 표지(<bf-pre>·<bf-chs>)로 찾는다)
  if meta.at("chapter_recto", default: false) {
    counter("bf-recto").step()
    context [#metadata(counter("bf-recto").get().first()) <bf-pre>]
    pagebreak(weak: true, to: "odd")
    context [#metadata(counter("bf-recto").get().first()) <bf-chs>]
  }
  let info = ch-info(title)
  chapter-state.update(s => (num: s.num + 1, title: title))
  refs-state.update(title.starts-with("사용한 1차 자료"))
  counter("bf-tbl-n").update(0)
  // 앞 장의 부동 그림(placement: auto)이 다음 장 머리 뒤로 흘러가지 않게 여기서 모두 내려놓는다
  // (2026-09-26 실측: 장 끝 그림 4점이 다음 장 안에 앉음)
  place.flush()
  // book.json "chapter_cover": true → 번호 장(N장)은 단독 장표지 면으로 열고, 본문은 다음 면 맨 위에서
  // 런인 머리 없이 시작한다(2026-10-19 이신우 지시). 프롤로그·에필로그는 종전 런인 머리.
  let is-cover = meta.at("chapter_cover", default: false) and info.label == "CHAPTER" and info.num != none
  if is-cover { chapter-cover(info, title, t) } else {
  // 위 간격은 블록 밖의 비-weak v — 머리가 다음 쪽으로 밀리면 간격은 앞 쪽 꼬리에 남고
  // 머리는 판면 상단에 앉는다(블록 above/weak v 는 밀린 블록과 함께 이동해 G7-FRAME 드리프트를 만든다).
  // book.json "chapter_newpage": true → 장마다 새 면에서, 위 2행 비우고 시작(종이책 에세이)
  if newpage { v(2 * grid-pitch) }
  else { v(1.2 * grid-pitch, weak: true) }   // 면 중간 장 머리 위 여백(면 맨 위에서는 약한 간격이라 소거)
  block(width: 100%, sticky: true, breakable: false, above: 0pt, below: 0pt, {
    // 북마크·목차용 숨은 제목은 흐름 밖(place)에 — 흐름 안에 두면 heading 의 위아래 간격(≈36pt)이
    // 보이지 않게 남아 모든 장 머리 위에 빈 띠를 만든다(v4 실측).
    place(top + left, hide(heading(level: 1, outlined: true, bookmarked: true, title)))
    [#metadata((kind: "chapter", title: title, label: info.label, num: info.num, chip: info.chip)) <bf-ch>]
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
          keep-words(title.replace(regex("^제?[0-9]+장\\s+"), "")))))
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
    place(top + left, dx: 17mm, dy: 74mm, block(width: TT.trim.w - 34mm, {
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
    let h = measure(block(width: TT.trim.w - TT.margin.left - TT.margin.right - 20pt, inner)).height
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

// ---- 표 열 배분: 열별 최대 자연 폭(한 줄 기준)을 12~64mm 로 잘라 fr 가중치로 --------------
// 열 수가 많은 표(6열 이상)는 글자·안쪽 여백을 줄인다. 열 폭 하한 = 그 열에서 가장 긴 낱말(띄어쓰기
// 단위) 폭 — 한글 낱말이 음절 중간에서 끊겨 "브랜/드"처럼 되는 것을 막는다(2026-09-26 GEO 책).
#let tbl-wide = 6
#let tbl-size(ncol) = if ncol >= tbl-wide { 7.6pt } else { 8.4pt }
#let tbl-inset(ncol) = if ncol >= tbl-wide { (x: 3.6pt, y: 4.4pt) } else { (x: 6pt, y: 5pt) }
#let plain-text(c) = {
  if type(c) == str { c }
  else if c.has("text") { c.text }
  else if c.has("children") { let r = c.children.map(plain-text).join(); if r == none { "" } else { r } }
  else if c.has("body") { plain-text(c.body) }
  else { " " }
}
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
    for word in plain-text(body).split(" ") {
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
  let ws = if nat.sum() <= tw { nat } else {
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
    // 홀수쪽(오른쪽 면)은 오른쪽 정렬 — 제목 · 쪽번호가 오른쪽 끝, 짝수쪽(왼쪽 면)은 왼쪽 정렬 — 쪽번호 · 제목이
    // 왼쪽 끝. 펼치면 쪽번호 둘이 바깥쪽(재단 쪽)에 온다(2026-10-19 이신우 지시, 이전 안쪽 배치를 뒤집음).
    // pn 은 PDF 쪽과 같은 인쇄 쪽번호(표지=1, 되감지 않음)라 뷰어 쪽번호·홀짝과 같다.
    footer: context {
      let pn = counter(page).get().first()
      // 장 시작을 홀수 면에 맞추느라 넣은 빈 면은 쪽번호도 러닝푸터도 없이 비운다
      // 빈 면 = 다음 면에서 장이 시작하고, 그 장의 개면 표지가 앞 면에 있거나 이 면 맨 위에 있는 짝수 면
      let hp = here().page()
      if query(<bf-chcover>).any(m => m.location().page() == hp) { return }
      let nxt = query(<bf-chs>).filter(c => c.location().page() == hp + 1)
      if calc.even(hp) and nxt.len() > 0 {
        let pre = query(<bf-pre>).filter(m => m.value == nxt.first().value)
        if pre.len() > 0 {
          let pl = pre.first().location()
          if pl.page() < hp or (pl.page() == hp and pl.position().y < t.margin.top + 1pt) { return }
        }
      }
      let prev = query(selector(<bf-ch>).before(here()))
      set text(font: t.sans-font, size: 7.5pt, fill: t.muted, tracking: 0.04em)
      if prev.len() > 0 {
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
        else            { page-no; h(2.6mm); chap; h(1fr) }   // 홀수쪽 오른쪽 정렬·짝수쪽 왼쪽 정렬(2026-10-19 이신우 지시)
      } else if query(selector(<bf-author>).before(here())).len() > 0 and meta.at("layout", default: none) != "solo-basic" {
        // 저자 소개 면: 장 라벨 없이 쪽번호만. solo-basic 은 저자 소개가 번호 없는 차례 앞이라 비운다(2026-12-19)
        let page-no = text(size: 8pt, weight: "bold", fill: t.brand, number-width: "tabular", str(pn))
        if calc.odd(pn) { h(1fr); page-no } else { page-no; h(1fr) }
      }
      // 표지·속표지·차례는 번호 없이 센다
    },
    header: none,
  )
  set text(font: t.body-font, size: t.body-size, weight: "medium", fill: t.ink, lang: "ko", region: "KR")
  set text(costs: (orphan: 100%, widow: 100%, runt: 200%))
  // 문단 간격 = 행간 + 격자 N행(book.json "para_spacing_rows", 기본 1행). 1~2줄짜리 짧은 문단이 많은
  // 원고는 1행이면 면이 성기다(G8-STRETCH) → 0.5행 안팎으로 줄인다.
  set par(justify: true, leading: t.body-leading,
          spacing: t.body-leading + meta.at("para_spacing_rows", default: 1.0) * grid-pitch)

  // 중제목 여백은 제목 블록 자신의 above/below 로 준다 — 약한 v() 는 앞 문단 간격과 겹칠 때
  // 작은 쪽으로 정리돼 실측 15pt(문단 간격 31pt 의 절반)로 붙어 보였다(2026-09-25 실측).
  show par: it => context if refs-state.get() {
    set text(size: 8.2pt)
    set par(leading: 0.95em, spacing: 1.25em, justify: false)
    it
  } else { it }
  show heading.where(level: 2): it => block(sticky: true, above: h2-above, below: h2-below,
    text(font: t.sans-font, size: t.heading2-size, weight: "bold", fill: t.brand, tracking: -0.02em, it.body))
  show heading.where(level: 3): it => block(sticky: true, above: h3-above, below: h3-below, {
      box(baseline: -0.12em, circle(radius: 2.2pt, fill: t.brand))
      h(6pt)
      text(font: t.sans-font, size: t.heading3-size, weight: "bold", fill: c-deep, it.body)
    })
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
    show regex("\S+"): w => box(w)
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
      link(it.dest, it.body.text.replace("/", "/" + sym.zws).replace(".", "." + sym.zws).replace("&", "&" + sym.zws).replace("=", "=" + sym.zws).replace("?", "?" + sym.zws).replace("%", sym.zws + "%").replace("-", "-" + sym.zws).replace("_", "_" + sym.zws))
    } else { text(fill: t.brand, it) }
  }

  if cover != none { cover }
  // layout solo-basic(2026-12-19, 두온 1인 저자 기본 구조): 표지 → 저자 소개 → 차례 → 본문 → 판권.
  // 속표지는 book.json "title_page": true 일 때만. 저자 소개 카드는 build.py 가 front 로 넘긴다.
  let solo = meta.at("layout", default: none) == "solo-basic"
  if not solo or meta.at("title_page", default: false) {
    a5-title-page(meta, t)
    // book.json "title_verso_blank": true → 속표지 뒷면을 빈 면으로(종이책, 2026-10-19 이신우 지시)
    if meta.at("title_verso_blank", default: false) { page(header: none, footer: none, fill: t.paper, []) }
  }
  if front != none { pagebreak(weak: true); front; pagebreak(weak: true) }
  if toc { a5-toc(meta, t, title: toc-title) }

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

#let author-card-box(body) = block(
  width: 100%, breakable: false, fill: c-pale, radius: 3mm,
  inset: (x: 9mm, y: 9mm), above: grid-pitch, below: 1.5 * grid-pitch, {
    // 약력이 긴 저자는 book.json "author_card_size"(pt)로 급수를 낮춰 한 면에 앉힌다
    let cs = meta.at("author_card_size", default: 10.5) * 1pt
    let big = cs >= 10pt
    set par(spacing: if big { 1.6em } else { 1.25em }, leading: if big { 1.0em } else { 0.85em },
            first-line-indent: 0em, justify: false)
    set text(font: TT.sans-font, size: cs, fill: TT.ink)
    rect(width: 12mm, height: 1.4pt, fill: c-brand)
    v(4mm)
    // assets/author.png(또는 .jpg)가 있으면 오른쪽 위에 저자 사진
    let photo = meta.at("author_photo", default: none)
    if photo != none {
      grid(columns: (1fr, 27mm), column-gutter: 5mm, align: (left + top, right + top),
        author-sections(body), image("../../assets/" + photo, width: 27mm))
    } else { author-sections(body) }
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
  [#metadata("author") <bf-author>]
  author-card-box(body)
  pagebreak(weak: true)
}

#let bf-callout(kind: "info", title: none, body) = {
  if kind == "info" { part-band(title, body) }
  else if kind == "quote" { author-card(title, body) }
  else if kind == "tip" { prompt-panel(title, body) }
  else if kind == "warn" { gift-card(title, body) }
  else { callout(kind: kind, title: title, t: TT, body) }
}
#let bf-stat(value, label) = stat(value, label, t: TT)
// 매뉴얼북 화면 그림(2026-12-20): book.json "figure_width_pct"(예: 75)는 전폭 그림만 줄이고(도해 사이드카 mm 폭은 그대로),
// "figure_placement": "inline" 이면 그림을 떠다니게 하지 않고 본문 그 자리(따라 하기 단계 아래)에 둔다.
#let bf-fig(path, caption: none, source: none, width: 100%) = {
  let pct = meta.at("figure_width_pct", default: none)
  let width = if width == 100% and pct != none { pct * 1% } else { width }
  let placement = if meta.at("figure_placement", default: "auto") == "inline" { none } else { auto }
  let fig = bookfig(path, caption: caption, source: source, width: width, placement: placement, t: TT)
  // 제자리 그림은 위아래를 격자 1행으로 묶는다(기본 간격은 약 2행이라 화면 그림이 많은 면에 빈 띠가 생김)
  if placement == none { block(width: 100%, above: grid-pitch * 0.75, below: grid-pitch * 0.75, fig) } else { fig }
}
// 표 위아래 = 격자 1행(문단·패널과 같은 리듬)
// 짧은 표(판면 높이의 55% 이하)는 쪼개지 않는다 — 면 끝에 머리 행 + 한두 행만 남고 나머지가
// 다음 면으로 넘어가는 모양을 막는다(2026-09-26 GEO 책). 긴 표는 쪼개되 머리 행이 반복된다.
#let bf-tbl(caption: none, source: none, body) = context {
  let tw = TT.trim.w - TT.margin.left - TT.margin.right
  let h = measure(body, width: tw).height
  let keep = h <= 0.55 * (TT.trim.h - TT.margin.top - TT.margin.bottom)
  // 원고 캡션이 이미 "표 1 …"·"표 4-9 …"로 시작하면 자동 번호를 붙이지 않는다(번호 이중 표기 방지, 2026-12-20).
  // 그 밖의 캡션은 종전대로 bf-tbl-base 가 "표 장-순번"을 붙인다.
  let s = if caption != none { plain-text(caption) } else { "" }
  let m = s.match(regex("^(표\\s*[0-9A-Z]+(-[0-9]+)?\\.?)\\s+"))
  block(width: 100%, above: grid-pitch, below: grid-pitch, breakable: not keep,
    if m == none { bf-tbl-base(caption: caption, source: source, t: TT, body) } else {
      block(sticky: true, below: 2mm, {
        set par(justify: false, first-line-indent: 0em)
        text(font: TT.sans-font, size: 8.5pt, weight: "semibold", fill: TT.brand, m.captures.at(0))
        box(width: 0.6em)
        text(font: TT.sans-font, size: 8.5pt, fill: TT.ink, s.slice(m.end))
      })
      body
      if source != none {
        v(1.5mm)
        text(font: TT.sans-font, size: 7.5pt, fill: TT.muted, [자료: #source])
      }
    })
}
