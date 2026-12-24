"""Kiểm tra chín CSV Athena và tái tạo bảng tổng hợp tuần 3. Chỉ dùng thư viện chuẩn."""
from pathlib import Path
from collections import Counter, defaultdict
import argparse
import csv
import io
import json

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "evidence/week-03/query-results"
OUT = ROOT / "docs/week-03/monitoring-summary.csv"


def require(ok, message):
    if not ok:
        raise ValueError(message)


def read(name, columns):
    with (DATA / (name + ".csv")).open(encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        require(set(columns.split()) <= set(reader.fieldnames or []), "Sai cột " + name)
        rows = list(reader)
        require(all(None not in r and None not in r.values() for r in rows), "Sai dòng " + name)
        return rows


def actor_name(arn):
    if ":assumed-role/voclabs/" in arn:
        return "voclabs"
    if ":assumed-role/vocareum/" in arn:
        return "vocareum"
    if arn == "cloudtrail.amazonaws.com":
        return "CloudTrail"
    raise ValueError("Danh tính ngoài ba nhóm đã đối chiếu. Cần rà soát trước khi xuất.")


def summarize():
    q11, = read("q11-overview", "api_calls console_logins total_events")
    q12 = read("q12-api-frequency", "actor hour_utc api_calls api_errors")
    q13 = read("q13-api-ranking", "actor eventsource eventname api_calls")
    q14 = read("q14-login-by-ip", "actor sourceipaddress attempts")
    events = read("login-history", "actor eventid outcome eventtime ip_label")
    q14b = read("q14b-login-by-ip", "actor ip_label attempts successes failures other_results")
    q15b = read("q15b-failed-logins", "ip_label failed_logins status")
    q16b = read("q16b-new-ip", "actor day_utc ip_label status successes")
    q17 = read("q17-api-errors", "errorcode error_count total_errors")
    calls, errors, sources, detail = Counter(), Counter(), Counter(), Counter()
    hourly = defaultdict(Counter)
    rows = []

    def add(q, item, group, value):
        rows.append([q, item, group, int(value)])

    for r in q12:
        n, e = int(r["api_calls"]), int(r["api_errors"])
        actor = actor_name(r["actor"])
        require(0 <= e <= n, "Số lỗi vượt số API")
        calls[actor] += n
        errors[actor] += e
        hourly[r["hour_utc"]][actor] += n
    for r in q13:
        sources[r["eventsource"]] += int(r["api_calls"])
        detail[actor_name(r["actor"])] += int(r["api_calls"])
    require(calls == detail and sum(calls.values()) == int(q11["api_calls"]), "Q11–Q13 lệch")
    add("Q11", "Sự kiện", "Trail", q11["total_events"])
    add("Q11", "Lượt gọi API", "Trail", q11["api_calls"])
    for name, count in calls.most_common():
        add("Q12", "Lượt gọi API", name, count)
        add("Q12", "API có mã lỗi", name, errors[name])
    for hour in sorted(hourly):
        add("Q12", "Lượt gọi API theo giờ UTC", hour, sum(hourly[hour].values()))
    add("Q13", "Nhóm danh tính / dịch vụ / API", "Tất cả", len(q13))
    add("Q13", "Nguồn sự kiện", "Tất cả", len(sources))
    for name, n in sources.most_common():
        add("Q13", "Lượt gọi theo nguồn", name, n)
    require(not q14 and int(q11["console_logins"]) == 0, "Kiểm tra lại phạm vi trail")
    add("Q14", "Đăng nhập", "Trail", 0)
    require(len(events) == len({r["eventid"] for r in events}) == 4, "Kiểm tra Event ID")
    require(all(r["outcome"] == "Success" for r in events), "Cập nhật phân tích đăng nhập")
    counts = Counter((r["actor"], r["ip_label"]) for r in events)
    require(len(counts) == len(q14b), "Q14b thiếu nhóm")
    for r in q14b:
        n = counts[r["actor"], r["ip_label"]]
        require(n == int(r["attempts"]) == int(r["successes"]) and n > 0
                and int(r["failures"]) == int(r["other_results"]) == 0, "Sai Q14b")
        add("Q14b", "Đăng nhập thành công", r["ip_label"], n)
    require(not q15b, "Q15b có lượt thất bại ngoài dự kiến")
    add("Q15b", "Khoảng 10 phút có lỗi đăng nhập", "Event History", len(q15b))
    expected = Counter()
    for r in events:
        day = r["eventtime"][:10]
        prev = {e["ip_label"] for e in events if e["actor"] == r["actor"] and e["eventtime"][:10] < day}
        status = "NO_HISTORY" if not prev else ("KNOWN_IP" if r["ip_label"] in prev else "NEW_IP")
        expected[day, r["actor"], r["ip_label"], status] += 1
    actual = Counter()
    for r in q16b:
        actual[r["day_utc"], r["actor"], r["ip_label"], r["status"]] += int(r["successes"])
    require(expected == actual, "Sai lịch sử IP")
    for flag, n in sorted(Counter(k[-1] for k in actual).items()):
        add("Q16b", "Nhóm ngày / danh tính / IP", flag, n)
    total = sum(int(r["error_count"]) for r in q17)
    require(total == sum(errors.values()) and all(int(r["total_errors"]) == total for r in q17),
            "Q12 và Q17 lệch")
    add("Q17", "API có mã lỗi", "Tất cả", total)
    for r in q17:
        add("Q17", "API theo mã lỗi", r["errorcode"], r["error_count"])
    buf = io.StringIO(newline="")
    writer = csv.writer(buf, lineterminator="\n")
    writer.writerow(["Truy vấn", "Chỉ số", "Phạm vi", "Giá trị"])
    writer.writerows(rows)
    return buf.getvalue()


def make_jsonl():
    # Chỉ dùng sáu trường của bản xuất đã gắn nhãn. Không đọc JSON gốc có IP và ARN.
    keys = "eventid eventtime awsregion actor ip_label outcome".split()
    rows = read("login-history", " ".join(keys))
    for r in sorted(rows, key=lambda x: x["eventtime"]):
        require(r["actor"] == "ROLE-01" and r["ip_label"] in {"IP-01", "IP-02", "IP-03"},
                "Dữ liệu chưa được gắn nhãn")
        print(json.dumps({k: r[k] for k in keys}, separators=(",", ":")))


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    mode = p.add_mutually_exclusive_group()
    mode.add_argument("--write", action="store_true", help="Ghi lại bảng tổng hợp")
    mode.add_argument("--jsonl", action="store_true", help="Xuất lại bốn sự kiện đã gắn nhãn ra stdout")
    args = p.parse_args()
    report = summarize()
    if args.jsonl:
        make_jsonl()
    elif args.write:
        OUT.write_text(report, encoding="utf-8-sig", newline="")
    else:
        require(OUT.read_text(encoding="utf-8-sig") == report, "Bảng tổng hợp khác CSV")
        print("OK: 9 CSV / Q11-Q14, Q14b-Q16b, Q17")
