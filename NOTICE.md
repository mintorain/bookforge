# NOTICE — 저작권·라이선스 고지

## 1. 이 저장소의 출처

이 저장소는 **[gongnyang/bookforge](https://github.com/gongnyang/bookforge)** 를 포크해 수정한 것입니다.

| 구분 | 저작권자 | 라이선스 |
|---|---|---|
| 원본 코드·문서·스타일 팩 6종·예시 PDF | © 2026 gongnyang | MIT ([LICENSE](LICENSE)) |
| 포크 추가·수정분 ([CHANGELOG-FORK.md](CHANGELOG-FORK.md)에 목록) | © 2026 mintorain (두온교육) | MIT ([LICENSE](LICENSE)) |

- MIT 라이선스 조건에 따라 원 저작권 고지(`Copyright (c) 2026 gongnyang`)와 허가 문구를 [LICENSE](LICENSE)에 그대로 유지합니다.
- 포크 추가분도 같은 MIT 조건으로 공개합니다. 포크 추가분을 재배포할 때도 LICENSE 전문과 두 저작권 줄을 함께 포함해야 합니다.
- 이 포크는 원 저작자의 공식 배포판이 아니며, 원 저작자가 이 포크의 수정 내용을 보증하지 않습니다.

## 2. 포함된 제3자 저작물

| 저작물 | 저작권자 | 라이선스 | 비고 |
|---|---|---|---|
| Pretendard, Noto Serif KR, Paperlogy, Gmarket Sans, Barlow | 각 폰트 저작권자 | SIL OFL 1.1 | 원본 저장소에 동봉된 그대로. 상세는 [assets/fonts/LICENSES.md](assets/fonts/LICENSES.md) |
| AntV SSR 번들 (`vendor/antv-ssr.bundle.mjs`) | AntV | MIT | 원본 저장소에 동봉된 그대로 |
| 도해 작성 명세 ([references/diagrams.md](references/diagrams.md)) | cathrynlavery/diagram-design | MIT | 원본 저장소가 재서술해 흡수 |

## 3. 포함하지 않은 저작물 (직접 준비)

### KoPubWorld 돋움체 — `practical-a5` 스타일이 사용

- 저작권: `Copyright (c) 2018 한국출판인회의. All rights reserved. Font designed by FONTRIX Inc.`
- 지적재산권: 문화체육관광부, 한국출판인회의
- 상표: KoPubWorldBatang / KoPubWorldDotum is a registered trademark of Korea Publisher Society. 이 저장소는 서체를 식별하기 위해서만 이름을 씁니다.
- 라이선스: 「'KoPub서체' 및 'KoPubWorld서체' 라이선스 약관」(OFL 아님). 약관 해석이 갈리는 조항이 있어 **이 저장소에는 폰트 파일을 넣지 않습니다.**
- 준비 방법: 한국출판인회의 공식 배포처(https://www.kopus.org)에서 내려받아 `assets/fonts/KoPubWorldDotum-{Light,Medium,Bold}.ttf`로 두거나 `python3 scripts/fetch_fonts.py`를 씁니다. 로컬 파일은 `.git/info/exclude`로 커밋되지 않게 막아 두었습니다.
- **상업 출판 주의**: 약관에 "유료로 판매하는 등 상업적 행위는 사전 동의가 있지 않는 한 금지" 조항이 있습니다. 서체를 넣은 전자책을 판매할 계획이면 약관 전문을 확인하고, 필요하면 한국출판인회의에 사전 확인을 받으세요. 판단이 어렵다면 OFL 서체(Pretendard 등)로 바꿔 빌드할 수 있습니다. 상세 검토는 [references/font-licenses.md](references/font-licenses.md) §3.

### 책 원고·표지·QR 이미지

`practical-a5` 스타일을 만들며 조판한 실제 책(원고, 표지 이미지, QR 코드)은 저자와 출판사의 저작물이므로 이 저장소에 포함하지 않습니다. 스타일 팩에는 그 책의 문장이 들어 있지 않습니다.
