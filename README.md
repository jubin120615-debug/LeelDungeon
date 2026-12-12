# Leel Dungeon

르엘 UI의 「르엘 던전」을 혼자 도는 애드온으로 떼어 낸 것이에요. (WoW Forever)

- 던전 탭: 던전 목록 · 파티 글 · 우두머리별 드랍 · 입구 길잡이 · 레이드
- 선입 탭: 선입 보드 · 미리 선입 · 귓속말로 바로 전달
- 파티 찾기 보드
- 르엘 UI(통합판)가 켜져 있고 그 안에 르엘 던전이 있으면 겹치지 않게 쉬어요

## 만들기

소스는 르엘 UI 저장소에서 뽑아요. 르엘 UI를 고친 뒤 다시 돌리면 따라와요.

```
python3 tools/build.py ../leelui      # 파일 만들기
lua5.1 tools/mockrun.lua              # 가짜 환경에서 불러 보기 (오류만)
```

손으로 고치는 파일은 `tools/src/` 에 있어요 (Compat.lua · Launcher.lua · 단독판 그림).

## 자료 출처

- 드랍 자료: [WoWSims Forever](https://github.com/wowsims/forever) (MIT) · LICENSE-WoWSims.txt
- 던전 목록 · 우두머리: [Forever Dungeon Routes](https://github.com/Checkov23/ForeverDungeonRoutes) 1.5.6 (MIT · Checkov23) · LICENSE-ForeverDungeonRoutes.txt
- 글꼴: 나눔고딕 · Barlow Condensed (SIL OFL)
