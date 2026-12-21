"""
피부톤 3단계 분류 모델 학습 · 평가 · 아두이노 C++ 코드 생성

데이터: 11K Hands 원본 (Afifi, 2019) — https://sites.google.com/view/11khands
    HandInfo.csv : 이미지별 피험자 ID, 피부색, 손등/손바닥 등 메타데이터
    Hands/       : 이미지 압축을 푼 폴더

실행:
    pip install -r requirements.txt
    python train_skin_tone.py

동작:
    1) 특성 추출: 이미지에서 피부색 특성을 뽑아 features.csv로 저장
       (오래 걸리는 단계. features.csv가 있으면 건너뛰고 재사용)
    2) 분석: 결과를 화면에 출력하고 results.txt에도 저장
       - 피부톤 단계별 이미지 수 / 사람 수
       - 이미지 단위 분할 vs 사람 단위 분할 비교 (데이터 누수 확인)
       - 손등만 / 전체, 원본 특성 / 비율 특성 조합별 성능 (사람 단위 분할)
       - 최종 모델의 기준선, 정확도, balanced accuracy, 분류 리포트, 혼동행렬
    3) C++ 생성: 최종 모델을 predictSkinTier.h로 저장 (펌웨어에서 #include)
"""
import os
import sys
import time
import warnings

import numpy as np
import pandas as pd
from sklearn.metrics import (accuracy_score, balanced_accuracy_score,
                             classification_report, confusion_matrix)
from sklearn.model_selection import (KFold, StratifiedGroupKFold,
                                     cross_val_score)
from sklearn.tree import DecisionTreeClassifier

warnings.filterwarnings("ignore")

# ------------------------------------------------------------------
# 설정
# ------------------------------------------------------------------
META_CSV = "HandInfo.csv"     # 원본 메타데이터 (피험자 ID, 피부색, 손등/손바닥 등)
IMAGE_DIR = "Hands"           # 원본 이미지 압축을 푼 폴더
FEATURE_CSV = "features.csv"
RESULT_TXT = "results.txt"
HEADER_OUT = "predictSkinTier.h"
RANDOM_STATE = 42
N_FOLDS = 5           # 5겹 교차검증 (매번 사람의 20%가 테스트)
N_REPEATS = 6         # 사람 배정을 바꿔 가며 5겹 교차검증을 반복 → 총 30회 평가

FEATURE_SETS = {
    "raw": ["R", "G", "B", "R_Ratio"],   # 기존 모델과 같은 특성 (절댓값 포함)
    "ratio": ["R_Ratio", "G_Ratio"],     # 밝기에 덜 민감한 비율 특성만
}
SUBSETS = ["all", "dorsal"]              # 전체 이미지 / 손등 이미지만
DEPTH_CANDIDATES = [2, 3, 4, 5, 6, 8, 10, 15, None]

# C++로 내보낼 최종 모델 조합 (결과를 보고 바꿀 수 있음)
FINAL_SUBSET = "dorsal"
FINAL_FEATURES = "ratio"

TIER_NAMES = {1: "Fair", 2: "Medium", 3: "Dark"}


# ------------------------------------------------------------------
# 출력을 화면과 results.txt에 동시에 기록
# ------------------------------------------------------------------
class Tee:
    def __init__(self, path):
        self.file = open(path, "w", encoding="utf-8")
        self.stdout = sys.stdout

    def write(self, s):
        self.stdout.write(s)
        self.file.write(s)

    def flush(self):
        self.stdout.flush()
        self.file.flush()


# ------------------------------------------------------------------
# 1. 특성 추출 (features.csv가 없을 때만)
# ------------------------------------------------------------------
def load_metadata():
    """원본 HandInfo.csv를 읽고 이미지 파일 경로를 붙인다."""
    meta = pd.read_csv(META_CSV)
    meta.columns = [c.strip() for c in meta.columns]
    cols = {c.lower(): c for c in meta.columns}
    need = {"id": None, "skincolor": None, "aspectofhand": None, "imagename": None}
    for k in need:
        need[k] = cols.get(k)
    if None in need.values():
        sys.exit(f"HandInfo.csv 열 이름이 예상과 다릅니다: {list(meta.columns)}")

    paths = {}
    for root, _, fnames in os.walk(IMAGE_DIR):
        for f in fnames:
            paths[f] = os.path.join(root, f)
    meta["path"] = meta[need["imagename"]].map(paths)
    missing = meta["path"].isna().sum()
    print(f"HandInfo.csv: {len(meta)} rows, image files found: {len(meta) - missing}, missing: {missing}")
    return meta.rename(columns={need["id"]: "Person", need["skincolor"]: "Skin_Label",
                                need["aspectofhand"]: "Aspect"})


def extract_features():
    from PIL import Image

    meta = load_metadata()
    meta = meta[meta["path"].notna()].reset_index(drop=True)

    rows, start, n = [], time.time(), len(meta)
    for i, rec in meta.iterrows():
        label = str(rec["Skin_Label"]).strip().lower()
        if label not in ("very fair", "fair", "medium", "dark"):
            continue
        tier = 1 if label in ("very fair", "fair") else (2 if label == "medium" else 3)

        img = np.asarray(Image.open(rec["path"]).convert("RGB"))
        h, w = img.shape[:2]
        if h < 50 or w < 50:
            continue

        # 중앙 50% 영역 → 흰 배경(밝은 픽셀)과 그림자(어두운 픽셀) 제거 → 중앙값
        roi = img[int(h * 0.25):int(h * 0.75), int(w * 0.25):int(w * 0.75), :3]
        px = roi.reshape(-1, 3)
        mask = (px[:, 0] < 235) & (px[:, 1] < 235) & (px[:, 2] < 235) & \
               (px[:, 0] > 40) & (px[:, 1] > 30) & (px[:, 2] > 20)
        skin = px[mask]
        if len(skin) < 100:
            continue

        r, g, b = np.median(skin, axis=0).astype(float)
        total = r + g + b + 1e-6
        rows.append({
            "R": r, "G": g, "B": b,
            "R_Ratio": r / total, "G_Ratio": g / total,
            "Skin_Type": tier, "Skin_Label": label,
            "Person": str(rec["Person"]), "Aspect": str(rec["Aspect"]).strip().lower(),
            "Image": os.path.basename(rec["path"]),
        })
        if (i + 1) % 500 == 0:
            el = time.time() - start
            print(f"  {i + 1}/{n} images ({el:.0f}s, about {el / (i + 1) * (n - i - 1) / 60:.0f} min left)")

    df = pd.DataFrame(rows)
    df.to_csv(FEATURE_CSV, index=False)
    print(f"Saved {len(df)} rows to {FEATURE_CSV} ({time.time() - start:.0f}s)")
    return df


# ------------------------------------------------------------------
# 2. 분석
# ------------------------------------------------------------------
# Dark 단계는 14명뿐이라 분할 한 번의 결과는 분할 운에 크게 흔들린다. 그래서
# - 사람 단위 층화 5겹 교차검증(StratifiedGroupKFold)으로 매 테스트 세트에 세 단계가 모두
#   들어가게 하고, 사람 배정을 바꿔 N_REPEATS번 반복해 총 N_FOLDS × N_REPEATS회 평가한다.
# - 깊이는 매번 학습 데이터 안의 교차검증으로만 고른다(중첩 검증, 테스트 데이터는 쓰지 않음).
# - 모든 성능은 평균 ± 표준편차로 보고한다.

def pct(x):
    return f"{x * 100:5.1f}%"


def mean_sd(xs):
    xs = np.asarray(xs, dtype=float)
    return f"{np.nanmean(xs) * 100:5.1f} ± {np.nanstd(xs) * 100:4.1f}"


def subset(df, name):
    if name != "dorsal":
        return df
    part = df[df["Aspect"].str.contains("dorsal", na=False)]
    if part.empty:
        sys.exit("손등(dorsal) 이미지를 찾지 못했습니다. [A]의 '손 방향 값'을 확인해 주세요.")
    return part


def outer_splits(df, by_person=True):
    """(학습 인덱스, 테스트 인덱스)를 N_FOLDS × N_REPEATS개 만든다."""
    for rep in range(N_REPEATS):
        if by_person:
            cv = StratifiedGroupKFold(n_splits=N_FOLDS, shuffle=True, random_state=rep)
            it = cv.split(df, df["Skin_Type"], groups=df["Person"])
        else:
            it = KFold(n_splits=N_FOLDS, shuffle=True, random_state=rep).split(df)
        for tr, te in it:
            yield rep, tr, te


def make_tree(depth):
    return DecisionTreeClassifier(max_depth=depth, class_weight="balanced", random_state=RANDOM_STATE)


def depth_key(d):
    return 10 ** 6 if d is None else d


def choose_depth(train, feats, seed=RANDOM_STATE, repeats=1):
    """학습 데이터 안에서 사람 단위 층화 교차검증으로 깊이를 고른다 (테스트 데이터는 쓰지 않음).
    1-표준오차 규칙: 최고 점수와 통계적으로 구분되지 않는 깊이 중 가장 얕은 것을 고른다.
    점수가 비슷한 깊이 사이에서 선택이 흔들리는 것을 막고, 기기에 올릴 트리를 작게 유지한다."""
    scores = {}
    for d in DEPTH_CANDIDATES:
        s = []
        for r in range(repeats):
            cv = StratifiedGroupKFold(n_splits=N_FOLDS, shuffle=True, random_state=seed + r)
            s.extend(cross_val_score(make_tree(d), train[feats], train["Skin_Type"],
                                     groups=train["Person"], cv=cv, scoring="balanced_accuracy"))
        scores[d] = (np.mean(s), np.std(s, ddof=1) / np.sqrt(len(s)))
    best = max(scores, key=lambda d: scores[d][0])
    limit = scores[best][0] - scores[best][1]
    chosen = min((d for d in scores if scores[d][0] >= limit), key=depth_key)
    return chosen, scores


def evaluate(df, feats, tr_idx, te_idx, seed, depth="cv"):
    tr, te = df.iloc[tr_idx], df.iloc[te_idx]
    d = choose_depth(tr, feats, seed=seed)[0] if depth == "cv" else depth
    clf = make_tree(d).fit(tr[feats], tr["Skin_Type"])
    pred = clf.predict(te[feats])
    majority = tr["Skin_Type"].mode()[0]
    return {
        "depth": d,
        "train_acc": accuracy_score(tr["Skin_Type"], clf.predict(tr[feats])),
        "acc": accuracy_score(te["Skin_Type"], pred),
        "bal": balanced_accuracy_score(te["Skin_Type"], pred),
        "base": accuracy_score(te["Skin_Type"], np.full(len(te), majority)),
        "y": te["Skin_Type"].to_numpy(), "pred": pred,
        "dark_people": te.loc[te["Skin_Type"] == 3, "Person"].nunique(),
    }


def repeat(df, feats, depth="cv", by_person=True):
    return [evaluate(df, feats, tr, te, seed=100 + i, depth=depth)
            for i, (_, tr, te) in enumerate(outer_splits(df, by_person))]


def summarize(runs):
    acc = [r["acc"] for r in runs]
    base = [r["base"] for r in runs]
    return {
        "train": mean_sd([r["train_acc"] for r in runs]),
        "acc": mean_sd(acc), "bal": mean_sd([r["bal"] for r in runs]), "base": mean_sd(base),
        "beats": np.mean(np.array(acc) > np.array(base)),
    }


def analyze(df):
    import sklearn
    print("=" * 74)
    print("[A] 데이터 구성")
    print("=" * 74)
    print(f"scikit-learn {sklearn.__version__}, 평가: {N_FOLDS}겹 교차검증 × {N_REPEATS}회 반복 = {N_FOLDS * N_REPEATS}회")
    print(f"이미지 {len(df)}장, 사람 {df['Person'].nunique()}명")
    print(f"손 방향 값: {sorted(df['Aspect'].unique())}")
    for name in SUBSETS:
        part = subset(df, name)
        tbl = part.groupby("Skin_Type").agg(images=("Person", "size"), people=("Person", "nunique"))
        tbl.index = [TIER_NAMES[i] for i in tbl.index]
        print(f"\n<{name}>\n{tbl.to_string()}")
    mixed = df.groupby("Person")["Skin_Type"].nunique()
    print(f"\n피부톤 라벨이 두 개 이상 붙은 사람: {(mixed > 1).sum()}명")

    print("\n" + "=" * 74)
    print("[B] 분할 방식 비교: 기존 모델 설정 (전체 이미지, R·G·B·R_Ratio, depth 10)")
    print("=" * 74)
    feats = FEATURE_SETS["raw"]
    from sklearn.model_selection import train_test_split
    tr_i, te_i = train_test_split(np.arange(len(df)), test_size=0.2, random_state=RANDOM_STATE)
    one = evaluate(df, feats, tr_i, te_i, RANDOM_STATE, depth=10)
    print(f"기존 README 조건 재현 (이미지 단위, seed {RANDOM_STATE}): 테스트 정확도 {pct(one['acc'])}, "
          f"같은 테스트 세트의 다수 클래스 기준선 {pct(one['base'])}")
    print(f"\n{N_FOLDS * N_REPEATS}회 평가 (평균 ± 표준편차, %)")
    print(f"{'Split':<14}{'Train':>13}{'Test':>13}{'Bal.Test':>13}{'Baseline':>13}{'>Base':>8}")
    leak = {}
    for label, by_person in (("image-level", False), ("person-level", True)):
        runs = repeat(df, feats, depth=10, by_person=by_person)
        s = summarize(runs)
        leak[label] = runs
        print(f"{label:<14}{s['train']:>13}{s['acc']:>13}{s['bal']:>13}{s['base']:>13}{s['beats'] * 100:7.0f}%")
    print("(>Base: 테스트 정확도가 다수 클래스 기준선보다 높았던 평가의 비율)")

    print("\n" + "=" * 74)
    print("[C] 조합별 성능: 사람 단위 분할, 깊이는 매번 학습 데이터 내부 교차검증으로 선택")
    print("=" * 74)
    print(f"{'Subset':<8}{'Features':<9}{'Test':>13}{'Bal.Test':>13}{'Baseline':>13}{'>Base':>7}  선택된 깊이")
    combos = {}
    for sname in SUBSETS:
        part = subset(df, sname)
        for fname, feats in FEATURE_SETS.items():
            runs = repeat(part, feats)
            combos[(sname, fname)] = runs
            s = summarize(runs)
            depths = pd.Series([str(r["depth"] or "MAX") for r in runs]).value_counts()
            dtxt = ", ".join(f"{k}:{v}" for k, v in depths.items())
            print(f"{sname:<8}{fname:<9}{s['acc']:>13}{s['bal']:>13}{s['base']:>13}{s['beats'] * 100:6.0f}%  {dtxt}")

    print("\n" + "=" * 74)
    print(f"[D] 최종 조합: subset={FINAL_SUBSET}, features={FINAL_FEATURES}")
    print("=" * 74)
    runs = combos[(FINAL_SUBSET, FINAL_FEATURES)]
    print(f"테스트 세트의 Dark 단계 인원: 반복마다 {min(r['dark_people'] for r in runs)}~"
          f"{max(r['dark_people'] for r in runs)}명")
    labels = [1, 2, 3]
    names = [TIER_NAMES[c] for c in labels]
    recalls = np.array([confusion_matrix(r["y"], r["pred"], labels=labels, normalize="true").diagonal()
                        for r in runs])
    print("단계별 재현율 (실제 그 단계인 이미지를 맞힌 비율, 평균 ± 표준편차):")
    for i, n in enumerate(names):
        print(f"  {n:<7}{recalls[:, i].mean() * 100:5.1f} ± {recalls[:, i].std() * 100:4.1f}%")
    pooled = sum(confusion_matrix(r["y"], r["pred"], labels=labels) for r in runs)
    rowpct = pooled / pooled.sum(axis=1, keepdims=True) * 100
    print(f"\n누적 혼동행렬 ({N_FOLDS * N_REPEATS}회 테스트 결과 합산, 행 = 실제, 열 = 예측, 행 기준 %):")
    print(pd.DataFrame(np.round(rowpct, 1), index=names, columns=names).to_string())
    print("\n누적 분류 리포트:")
    ys = np.concatenate([r["y"] for r in runs])
    ps = np.concatenate([r["pred"] for r in runs])
    print(classification_report(ys, ps, labels=labels, target_names=names, digits=3, zero_division=0))

    feats = FEATURE_SETS[FINAL_FEATURES]
    part = subset(df, FINAL_SUBSET)
    d, scores = choose_depth(part, feats, repeats=N_REPEATS)
    print(f"배포용 깊이 선택 (해당 데이터 전체, 사람 단위 {N_FOLDS}겹 × {N_REPEATS}회 교차검증, "
          f"balanced accuracy 평균 ± 표준오차):")
    for k, (m_, se) in scores.items():
        print(f"  depth {str(k or 'MAX'):>4}: {m_ * 100:5.1f} ± {se * 100:3.1f}" + ("  <- 선택" if k == d else ""))
    deploy = make_tree(d).fit(part[feats], part["Skin_Type"])
    print(f"배포 모델: 깊이 {deploy.get_depth()}, 리프 {deploy.get_n_leaves()}개, 노드 {deploy.tree_.node_count}개 "
          f"(데이터 전체로 재학습)")

    print("\n피부톤별 특성 분포 (중앙값 [25%~75%]):")
    for t in labels:
        p = part[part["Skin_Type"] == t]
        desc = ", ".join(f"{f} {p[f].median():.4f} [{p[f].quantile(.25):.4f}~{p[f].quantile(.75):.4f}]"
                         for f in ("R_Ratio", "G_Ratio"))
        print(f"  {TIER_NAMES[t]:<7} {desc}")

    return deploy, feats, {"leak": leak, "combos": combos, "final": runs, "pooled": rowpct}


# ------------------------------------------------------------------
# 2-1. 그림 (README용, docs/ 폴더에 저장)
# ------------------------------------------------------------------
FIG_DIR = "docs"
TIER_COLORS = {1: "#257de0", 2: "#f47230", 3: "#00b894"}   # 검증된 범주형 색 순서 1~3
INK, INK2, GRID = "#191919", "#666666", "#e6e6e6"


def make_figures(df, summary):
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError:
        print("matplotlib이 없어 그림 생성을 건너뜁니다.")
        return
    os.makedirs(FIG_DIR, exist_ok=True)
    plt.rcParams.update({"font.size": 10, "axes.edgecolor": INK2, "axes.labelcolor": INK,
                         "xtick.color": INK2, "ytick.color": INK2, "axes.spines.top": False,
                         "axes.spines.right": False})

    # (1) 사람별 특성 분포: 손등 이미지의 사람별 중앙값, 한 점 = 한 사람
    part = subset(df, FINAL_SUBSET)
    per = part.groupby(["Person", "Skin_Type"])[["R_Ratio", "G_Ratio"]].median().reset_index()
    fig, ax = plt.subplots(figsize=(6.4, 4.6), dpi=150)
    for t in (1, 2, 3):
        p = per[per["Skin_Type"] == t]
        ax.scatter(p["R_Ratio"], p["G_Ratio"], s=34, color=TIER_COLORS[t], edgecolor="white",
                   linewidth=1.2, label=f"{TIER_NAMES[t]} (n={len(p)})", zorder=3)
    ax.grid(color=GRID, linewidth=0.8, zorder=0)
    ax.set_xlabel("R_Ratio = R / (R+G+B)")
    ax.set_ylabel("G_Ratio = G / (R+G+B)")
    ax.set_title("Skin-tone features per person (dorsal images, median per person)",
                 fontsize=10.5, color=INK, loc="left")
    ax.legend(frameon=False, loc="upper right")
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "feature_distribution.png"))
    plt.close(fig)

    # (2) 분할 방식과 기준선 비교
    rows = [("Original setup\nimage-level split", summary["leak"]["image-level"]),
            ("Original setup\nperson-level split", summary["leak"]["person-level"]),
            ("Revised model\nperson-level split", summary["final"])]
    fig, ax = plt.subplots(figsize=(6.4, 4.0), dpi=150)
    y = np.arange(len(rows))[::-1]
    h = 0.34
    series = [("acc", "Test accuracy", "#257de0"), ("bal", "Balanced accuracy", "#f47230"),
              ("base", "Majority-class baseline", "#9c9c9c")]
    for k, (key, lab, col) in enumerate(series):
        vals = [np.mean([r[key] for r in runs]) * 100 for _, runs in rows]
        sds = [np.std([r[key] for r in runs]) * 100 for _, runs in rows]
        pos = y + (1 - k) * h * 0.95
        ax.barh(pos, vals, height=h * 0.85, color=col, label=lab, zorder=3)
        ax.errorbar(vals, pos, xerr=sds, fmt="none", ecolor=INK2, elinewidth=1, capsize=2, zorder=4)
        for v, p_, sd in zip(vals, pos, sds):
            ax.text(v + sd + 1, p_, f"{v:.1f}", va="center", fontsize=8.5, color=INK)
    ax.axvline(100 / 3, color=INK2, linestyle=":", linewidth=1)
    ax.text(100 / 3 + 0.8, y[-1] - 0.55, "chance 33.3 (3 classes)", fontsize=8, color=INK2, va="center")
    ax.set_yticks(y)
    ax.set_yticklabels([r[0] for r in rows])
    ax.set_ylim(y[-1] - 0.75, y[0] + 0.55)
    ax.set_xlim(0, 85)
    ax.set_xlabel(f"% (mean ± SD over {N_FOLDS * N_REPEATS} test folds)")
    ax.grid(axis="x", color=GRID, linewidth=0.8, zorder=0)
    ax.legend(frameon=False, loc="lower left", bbox_to_anchor=(0, 1.02), ncol=3, fontsize=8.5,
              handlelength=1.2, columnspacing=1.2)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG_DIR, "split_comparison.png"))
    plt.close(fig)
    print(f"[Figures saved to {FIG_DIR}/]")


# ------------------------------------------------------------------
# 3. C++ 코드 생성
# ------------------------------------------------------------------
def export_tree_to_cpp(clf, feats, func_name="predictSkinTier"):
    """의사결정나무를 if-else C++ 함수로 변환한다.
    - 임계값은 소수점 6자리 float 리터럴로 출력 (비율 특성은 범위가 좁아 반올림하면 판별이 달라짐)
    - 모든 리프가 같은 클래스인 하위 트리는 return 한 줄로 합친다
    - 함수 시그니처는 펌웨어와 같게 고정하고, 필요한 비율 특성은 함수 안에서 계산한다"""
    t = clf.tree_
    lines = [f"int {func_name}(float R, float G, float B, float R_Ratio) {{"]
    used = {feats[f] for f in t.feature if f >= 0}
    if "G_Ratio" in used:
        lines.append("  float G_Ratio = G / (R + G + B + 0.0001f);")

    def uniform(node):
        if t.feature[node] == -2:
            return int(clf.classes_[np.argmax(t.value[node])])
        left, right = uniform(t.children_left[node]), uniform(t.children_right[node])
        return left if left is not None and left == right else None

    def recurse(node, depth):
        ind = "  " * (depth + 1)
        u = uniform(node)
        if u is not None:
            lines.append(f"{ind}return {u};")
            return
        name = feats[t.feature[node]]
        lines.append(f"{ind}if ({name} <= {t.threshold[node]:.6f}f) {{")
        recurse(t.children_left[node], depth + 1)
        lines.append(f"{ind}}} else {{")
        recurse(t.children_right[node], depth + 1)
        lines.append(f"{ind}}}")

    recurse(0, 0)
    lines.append("}")
    return "\n".join(lines)


def main():
    sys.stdout = Tee(RESULT_TXT)
    if os.path.exists(FEATURE_CSV):
        print(f"Using cached {FEATURE_CSV} (delete it to re-extract)")
        df = pd.read_csv(FEATURE_CSV, dtype={"Person": str, "Aspect": str})
    else:
        df = extract_features()

    model, feats, summary = analyze(df)
    make_figures(df, summary)
    cpp = export_tree_to_cpp(model, feats)
    with open(HEADER_OUT, "w", encoding="utf-8") as f:
        f.write("// Auto-generated by train_skin_tone.py - do not edit by hand\n#pragma once\n\n" + cpp + "\n")
    print(f"\n[C++ code saved to {HEADER_OUT}: {cpp.count(chr(10)) + 1} lines]")
    print(f"[All output saved to {RESULT_TXT}]")


if __name__ == "__main__":
    main()
