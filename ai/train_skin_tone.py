"""
피부톤 3단계 분류 모델 학습 및 아두이노 C++ 코드 생성

실행:
    pip install -r requirements.txt
    python train_skin_tone.py

출력:
    1. 피부톤 단계별 데이터 수와 다수 클래스 기준 정확도
    2. 트리 깊이별 학습/테스트 정확도
    3. 최종 모델(Depth 10)의 분류 리포트와 혼동행렬
    4. 아두이노에 붙여 넣을 predictSkinTier() C++ 함수 (predictSkinTier.h로도 저장)
"""
import time
import warnings

import hub
import numpy as np
import pandas as pd
from sklearn.metrics import (accuracy_score, balanced_accuracy_score,
                             classification_report, confusion_matrix)
from sklearn.model_selection import GroupShuffleSplit, train_test_split
from sklearn.tree import DecisionTreeClassifier

warnings.filterwarnings("ignore")

RANDOM_STATE = 42
FINAL_DEPTH = 10
# True로 바꾸면 피험자 ID 기준으로 학습/테스트를 나눈다 (README 11장 참고).
# 기본값 False는 README에 기록된 결과(이미지 단위 무작위 분할)를 그대로 재현한다.
PERSON_LEVEL_SPLIT = False
FEATURES = ["R", "G", "B", "R_Ratio"]
TIER_NAMES = {1: "Fair", 2: "Medium", 3: "Dark"}


# ------------------------------------------------------------------
# 1. 데이터 로드
# ------------------------------------------------------------------
ds = hub.load("hub://activeloop/11k-hands")
class_names = ds.skin_color.info.class_names

# 피험자 ID 텐서가 있으면 사람 단위로 학습/테스트를 나눈다 (같은 사람의 손이 양쪽에 섞이지 않도록)
ID_TENSOR = None
for name in ("id", "person_id", "subject_id"):
    try:
        if name in ds.tensors:
            ID_TENSOR = name
            break
    except Exception:
        pass


# ------------------------------------------------------------------
# 2. 특성 추출
# ------------------------------------------------------------------
rows = []
start = time.time()
for i, sample in enumerate(ds):
    label = class_names[sample.skin_color.numpy()[0]].strip().lower()
    if label not in ("very fair", "fair", "medium", "dark"):
        continue
    tier = 1 if label in ("very fair", "fair") else (2 if label == "medium" else 3)

    img = sample.images.numpy()
    h, w, _ = img.shape
    if h < 50 or w < 50:
        continue

    # 중앙 50% 영역만 사용 (손등 중심부)
    roi = img[int(h * 0.25):int(h * 0.75), int(w * 0.25):int(w * 0.75)]
    px = roi.reshape(-1, 3)

    # 흰 배경(밝은 픽셀)과 그림자(어두운 픽셀) 제거
    mask = (px[:, 0] < 235) & (px[:, 1] < 235) & (px[:, 2] < 235) & \
           (px[:, 0] > 40) & (px[:, 1] > 30) & (px[:, 2] > 20)
    skin = px[mask]
    if len(skin) < 100:
        continue

    r, g, b = np.median(skin, axis=0)
    r_ratio = round(r / (r + g + b + 1e-6), 4)
    r, g, b = round(r, 2), round(g, 2), round(b, 2)
    group = sample[ID_TENSOR].numpy().item() if ID_TENSOR else i
    rows.append([r, g, b, r_ratio, tier, group])

    if i % 1000 == 0:
        print(f"Processing: {i} samples done")

df = pd.DataFrame(rows, columns=FEATURES + ["Skin_Type", "Group"])
X, y = df[FEATURES], df["Skin_Type"]
print(f"\nExtraction completed: {len(df)} samples / {time.time() - start:.1f}s")


# ------------------------------------------------------------------
# 3. 학습/테스트 분할
# ------------------------------------------------------------------
if PERSON_LEVEL_SPLIT and ID_TENSOR:
    splitter = GroupShuffleSplit(n_splits=1, test_size=0.2, random_state=RANDOM_STATE)
    tr_idx, te_idx = next(splitter.split(X, y, groups=df["Group"]))
    X_train, X_test, y_train, y_test = X.iloc[tr_idx], X.iloc[te_idx], y.iloc[tr_idx], y.iloc[te_idx]
    print(f"Split: person-level (tensor '{ID_TENSOR}')")
else:
    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=RANDOM_STATE)
    print("Split: image-level random split")


# ------------------------------------------------------------------
# 4. 클래스 분포와 기준선
# ------------------------------------------------------------------
print("\n[Class distribution]")
print(y.map(TIER_NAMES).value_counts())
majority = y_train.mode()[0]
print(f"Majority-class baseline (always '{TIER_NAMES[majority]}'): "
      f"{accuracy_score(y_test, np.full(len(y_test), majority)) * 100:.2f}%")


# ------------------------------------------------------------------
# 5. 깊이별 성능 비교
# ------------------------------------------------------------------
print("\n[Depth limit test]")
print(f"{'Depth':<6}{'Train':>9}{'Test':>9}{'Bal.Test':>10}")
for depth in (5, 7, 10, 15, 20, None):
    clf = DecisionTreeClassifier(max_depth=depth, class_weight="balanced", random_state=RANDOM_STATE)
    clf.fit(X_train, y_train)
    tr = accuracy_score(y_train, clf.predict(X_train))
    te = accuracy_score(y_test, clf.predict(X_test))
    bal = balanced_accuracy_score(y_test, clf.predict(X_test))
    print(f"{str(depth or 'MAX'):<6}{tr * 100:>8.2f}%{te * 100:>8.2f}%{bal * 100:>9.2f}%")


# ------------------------------------------------------------------
# 6. 최종 모델 평가
# ------------------------------------------------------------------
final = DecisionTreeClassifier(max_depth=FINAL_DEPTH, class_weight="balanced", random_state=RANDOM_STATE)
final.fit(X_train, y_train)
pred = final.predict(X_test)

print(f"\n[Final model: depth {FINAL_DEPTH}]")
print(classification_report(y_test, pred, target_names=[TIER_NAMES[c] for c in final.classes_], digits=3))
print("Confusion matrix (rows = actual, cols = predicted):")
print(pd.DataFrame(confusion_matrix(y_test, pred),
                   index=[TIER_NAMES[c] for c in final.classes_],
                   columns=[TIER_NAMES[c] for c in final.classes_]))
print(f"Leaves: {final.get_n_leaves()}, depth: {final.get_depth()}")


# ------------------------------------------------------------------
# 7. 아두이노 C++ 코드 생성
# ------------------------------------------------------------------
def export_tree_to_cpp(clf, feature_names, func_name="predictSkinTier"):
    """학습된 의사결정나무를 if-else C++ 함수로 변환한다.
    임계값은 소수점 6자리로 출력한다. (R_Ratio는 0.40~0.53처럼 범위가 좁아
    소수점 둘째 자리로 자르면 Python 모델과 판별 결과가 달라진다.)"""
    t = clf.tree_
    lines = [f"int {func_name}(float R, float G, float B, float R_Ratio) {{"]

    def recurse(node, depth):
        ind = "  " * (depth + 1)
        if t.feature[node] != -2:
            name = feature_names[t.feature[node]]
            lines.append(f"{ind}if ({name} <= {t.threshold[node]:.6f}f) {{")
            recurse(t.children_left[node], depth + 1)
            lines.append(f"{ind}}} else {{")
            recurse(t.children_right[node], depth + 1)
            lines.append(f"{ind}}}")
        else:
            lines.append(f"{ind}return {clf.classes_[np.argmax(t.value[node])]};")

    recurse(0, 0)
    lines.append("}")
    return "\n".join(lines)


cpp = export_tree_to_cpp(final, FEATURES)
with open("predictSkinTier.h", "w", encoding="utf-8") as f:
    f.write("// Auto-generated by train_skin_tone.py\n#pragma once\n\n" + cpp + "\n")
print("\n[Arduino C++ code saved to predictSkinTier.h]")
