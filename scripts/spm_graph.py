#!/usr/bin/env python3
"""
SPM 로컬 패키지 의존성 그래프 생성기 (tuist graph 의 SPM 버전).

각 Packages/*/Package.swift 의 `.package(path: "../X")` 의존성과
project.yml 의 앱 타겟(WeatherApp) 의존성을 파싱해
의존성 그래프를 Mermaid / Graphviz DOT / 이미지(SVG·PNG·PDF)로 출력한다.

사용 예:
    python3 scripts/spm_graph.py                 # docs/ 에 mermaid(.md) + svg 생성
    python3 scripts/spm_graph.py --format mermaid # Mermaid 를 stdout 으로
    python3 scripts/spm_graph.py --format dot      # DOT 를 stdout 으로
    python3 scripts/spm_graph.py --render png --open
"""
from __future__ import annotations

import argparse
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PACKAGES_DIR = ROOT / "Packages"
PROJECT_YML = ROOT / "project.yml"

# 모듈을 계층으로 분류 — 시각화 색상/그룹용
LAYERS = {
    "app": ("앱", "#ffd6a5"),
    "feature": ("Feature", "#caffbf"),
    "design": ("DesignSystem", "#a0c4ff"),
    "data": ("Data", "#ffc6ff"),
    "domain": ("Domain", "#fdffb6"),
    "infra": ("Networking", "#9bf6ff"),
    "foundation": ("Core", "#d3d3d3"),
}


def layer_of(name: str) -> str:
    if name == "WeatherApp":
        return "app"
    if name.startswith("Feature"):
        return "feature"
    if name == "DesignSystem":
        return "design"
    if name == "Data":
        return "data"
    if name == "Domain":
        return "domain"
    if name == "Networking":
        return "infra"
    return "foundation"


def parse_packages() -> dict[str, list[str]]:
    """Packages/*/Package.swift → {모듈명: [로컬 의존 모듈명, ...]}"""
    graph: dict[str, list[str]] = {}
    for manifest in sorted(PACKAGES_DIR.glob("*/Package.swift")):
        text = manifest.read_text(encoding="utf-8")
        name_match = re.search(r'name:\s*"([^"]+)"', text)
        if not name_match:
            continue
        name = name_match.group(1)
        # .package(path: "../X") 형태의 로컬 의존성만 수집
        deps = re.findall(r'\.package\(\s*path:\s*"\.\./([^"]+)"', text)
        # 중복 제거 + 입력 순서 유지
        seen: list[str] = []
        for d in deps:
            if d not in seen:
                seen.append(d)
        graph[name] = seen
    return graph


def parse_app_target() -> list[str]:
    """project.yml 의 WeatherApp 타겟 의존성(- package: X) 수집."""
    if not PROJECT_YML.exists():
        return []
    text = PROJECT_YML.read_text(encoding="utf-8")
    # 'dependencies:' 블록 안의 '- package: X' 만 잡으면 앱 타겟 의존성과 일치
    return re.findall(r"-\s*package:\s*(\w+)", text)


def build_graph() -> dict[str, list[str]]:
    graph = parse_packages()
    app_deps = parse_app_target()
    if app_deps:
        graph["WeatherApp"] = app_deps
    return graph


def to_mermaid(graph: dict[str, list[str]]) -> str:
    lines = ["```mermaid", "flowchart TD"]
    # 노드 정의 (계층별 클래스)
    for node in graph:
        lines.append(f'    {node}["{node}"]')
    lines.append("")
    # 엣지
    for node, deps in graph.items():
        for dep in deps:
            lines.append(f"    {node} --> {dep}")
    lines.append("")
    # 계층 색상 classDef
    for layer, (_, color) in LAYERS.items():
        members = [n for n in graph if layer_of(n) == layer]
        if not members:
            continue
        lines.append(f"    classDef {layer} fill:{color},stroke:#333,color:#000;")
        lines.append(f"    class {','.join(members)} {layer};")
    lines.append("```")
    return "\n".join(lines)


def to_dot(graph: dict[str, list[str]]) -> str:
    lines = [
        "digraph SPMDependencies {",
        '    rankdir=TB;',
        '    node [shape=box, style="rounded,filled", fontname="Helvetica"];',
        '    edge [color="#555555"];',
    ]
    for node in graph:
        _, color = LAYERS[layer_of(node)]
        lines.append(f'    "{node}" [fillcolor="{color}"];')
    for node, deps in graph.items():
        for dep in deps:
            lines.append(f'    "{node}" -> "{dep}";')
    lines.append("}")
    return "\n".join(lines)


def render(dot_src: str, out_path: Path, fmt: str) -> bool:
    dot_bin = shutil.which("dot")
    if not dot_bin:
        print("⚠️  graphviz(dot)가 없어 이미지 렌더링을 건너뜁니다. (brew install graphviz)",
              file=sys.stderr)
        return False
    out_path.parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([dot_bin, f"-T{fmt}", "-o", str(out_path)],
                   input=dot_src, text=True, check=True)
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description="SPM 의존성 그래프 생성기")
    parser.add_argument("--format", choices=["mermaid", "dot"], default=None,
                        help="stdout 출력 형식 (지정 시 파일 생성 안 함)")
    parser.add_argument("--render", choices=["svg", "png", "pdf"], default="svg",
                        help="이미지 렌더 형식 (기본 svg)")
    parser.add_argument("--output", type=Path, default=None,
                        help="이미지 출력 경로")
    parser.add_argument("--open", action="store_true", help="생성 후 파일 열기")
    args = parser.parse_args()

    graph = build_graph()
    if not graph:
        print("❌ Packages/*/Package.swift 를 찾지 못했습니다.", file=sys.stderr)
        return 1

    # stdout 모드
    if args.format == "mermaid":
        print(to_mermaid(graph))
        return 0
    if args.format == "dot":
        print(to_dot(graph))
        return 0

    # 기본 모드: docs/ 에 mermaid(.md) + 이미지 생성
    docs = ROOT / "docs"
    docs.mkdir(exist_ok=True)
    md_path = docs / "dependency-graph.md"
    md_path.write_text(
        "# 모듈 의존성 그래프\n\n"
        "> `python3 scripts/spm_graph.py` 로 자동 생성됩니다. 수동 편집하지 마세요.\n\n"
        + to_mermaid(graph) + "\n",
        encoding="utf-8",
    )
    print(f"✅ Mermaid: {md_path.relative_to(ROOT)}")

    img_path = args.output or (docs / f"dependency-graph.{args.render}")
    if render(to_dot(graph), img_path, args.render):
        print(f"✅ 이미지: {img_path.relative_to(ROOT)}")
        if args.open:
            subprocess.run(["open", str(img_path)])

    # 요약
    print(f"\n모듈 {len(graph)}개, 의존 엣지 {sum(len(v) for v in graph.values())}개")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
