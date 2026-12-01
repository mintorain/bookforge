# practical-a5-duon (2026-11-24 재구성본)

2026-11-22 교정본을 만든 원래 스타일 파일은 다른 PC에 있고 이 PC와 원격 저장소에는 없었다.
이 폴더는 그 교정본 PDF를 기준으로 2026-11-24에 다시 만든 것이다. 원본과 같은 파일이 아니다.

- 바탕: bookforge `feature/practical-a5` 의 bfb64f5 판 `styles/practical-a5/theme.typ` (2026-09-25)
- 더한 것: `para_air`(문단 간격), `chip_jang`(장 번호 "1장"), `strip_chapter_prefix`, "N장." 제목 인식,
  부록 라벨(APPENDIX)과 "표 부록-N", `toc_depth: 2` 차례(장 띠, 네모, 점선), 체크 상자(☐ 를 그린 네모로),
  모든 칸이 빈 표 줄의 쓰는 높이 4.6mm
- 확인: 수정 전 원고(`_backup_20261123_수정전`)를 이 스타일로 조판하면 교정본과 쪽수(209, 205)와 모든 줄바꿈이 같고,
  글자 위치는 0.8pt 이내로 같다. 체크 상자 줄만 0.5pt 안팎 차이가 남는다.
- 쓰는 법: 이 폴더를 `~/bookforge/styles/practical-a5-duon` 으로 복사하고,
  `~/bookforge/scripts/g16_tokens.py` 의 `flow-part-grouped` styles 목록에 `"practical-a5-duon"` 을 더한다.
- 조판에 쓴 Typst: 0.15.1
