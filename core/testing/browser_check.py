"""Exercise AUTH, DASH and ADM against a disposable local instance."""
import os
import secrets
import sys
from pathlib import Path

from playwright.sync_api import expect, sync_playwright

TESTS_DIR = Path(__file__).resolve().parents[3] / "source" / "accoffice-frontend" / "tests"
if str(TESTS_DIR) not in sys.path:
    sys.path.insert(0, str(TESTS_DIR))
from auth_helper import ensure_lamp_on, login_with_credentials


ORIGIN = os.getenv("ACC_TEST_ORIGIN", "http://localhost:5173")


def exercise(page, username, password):
    page.set_default_timeout(10000)

    def button(text):
        return page.get_by_role("button", name=text, exact=True)

    def field(text):
        return page.get_by_label(text, exact=True)

    def login(name, secret):
        login_with_credentials(page, ORIGIN, name, secret)

    page.goto(ORIGIN + "/admin")
    login(username, password)
    pin_btn = page.locator('button[title="Ghim"]').first
    pin_card_text = pin_btn.locator("xpath=ancestor::div[contains(@class,'group')][1]").first.inner_text().splitlines()[0]
    pin_btn.click()
    page.reload()
    pinned_section = page.get_by_text("Công cụ đã ghim").locator("xpath=ancestor::div[2]")
    expect(pinned_section.get_by_text(pin_card_text, exact=False).first).to_be_visible()
    page.keyboard.press("Control+k")
    search = page.get_by_placeholder("Tìm nhanh công cụ, mã nghiệp vụ (VAT, MST, hợp đồng, PDF)…")
    expect(search).to_be_visible()
    page.keyboard.press("Escape")
    expect(search).to_have_count(0)
    page.keyboard.press("Control+k")
    search.fill("quan tri")
    page.keyboard.press("Enter")

    name = "kt" + secrets.token_hex(5)
    initial = "Aa1" + secrets.token_urlsafe(16)
    updated = "Bb2" + secrets.token_urlsafe(16)
    button("Thêm người dùng").click()
    field("Tên đăng nhập").fill(name)
    field("Họ và tên").fill("Nguyễn Thu")
    field("Email (tùy chọn)").fill(name + "@example.org")
    field("Mật khẩu ban đầu").fill(initial)
    button("Tạo tài khoản").click()
    expect(page.get_by_text("Đã tạo tài khoản.")).to_be_visible()
    button("Sửa " + name).click()
    field("Họ và tên").fill("Nguyễn Minh Thu " + name)
    button("Lưu thay đổi").click()
    expect(page.get_by_text("Nguyễn Minh Thu " + name)).to_be_visible()
    button("Nhật ký").click()
    field("Hành động").fill("Sửa tài khoản")
    button("Lọc nhật ký").click()
    expect(page.locator("tbody").get_by_text("Sửa tài khoản").first).to_be_visible()

    button("Cấu hình").click()
    vat = page.get_by_label("Thuế suất VAT mặc định")
    rate = "5" if vat.input_value() != "5" else "10"
    vat.select_option(rate)
    button("Thêm pháp nhân").click()
    field("Tên pháp nhân").last.fill("Doanh nghiệp thử")
    field("Mã số thuế").last.fill(str(secrets.randbelow(10**10)).zfill(10))
    field("Địa chỉ").last.fill("Đà Nẵng")
    button("Lưu cấu hình").click()
    expect(page.get_by_text("Đã lưu cấu hình.")).to_be_visible()
    page.get_by_role("navigation", name="Điều hướng chính").get_by_text("Thuế & MST", exact=True).click()
    expect(page.get_by_text(f"Thuế suất mặc định: {rate}%")).to_be_visible()
    expect(page.get_by_role("button", name=f"{rate}%", exact=True)).to_have_attribute("aria-pressed", "true")
    page.get_by_role("navigation", name="Điều hướng chính").get_by_role("link", name="Tổng quan", exact=True).click()
    recent_btn = page.get_by_role("button", name="Mở gần đây", exact=False)
    recent_btn.click()
    recent_panel = recent_btn.locator("xpath=ancestor::div[3]")
    expect(recent_panel.get_by_text("Thuế, MST & BHXH", exact=False).or_(recent_panel.get_by_text("Thuế & MST", exact=False)).first).to_be_visible()
    button("Đăng xuất").click()

    page.set_viewport_size({"width": 375, "height": 812})
    login(name + "@example.org", initial)
    page.goto(ORIGIN + "/admin")
    expect(page.get_by_role("button", name="Mở menu")).to_be_visible()
    expect(page.get_by_role("link", name="Admin", exact=True)).to_have_count(0)
    expect(page.get_by_text("Kế toán viên", exact=True)).to_be_visible()
    assert page.evaluate("document.documentElement.scrollWidth") <= 375
    button("Mở menu").click()
    page.get_by_role("link", name="Tài khoản", exact=True).click()
    field("Mật khẩu hiện tại").fill(initial)
    field("Mật khẩu mới").fill(updated)
    field("Xác nhận mật khẩu mới").fill(updated)
    button("Lưu mật khẩu").click()
    login(name, updated)
    button("Mở menu").click()
    page.get_by_role("link", name="Tài khoản", exact=True).click()
    button("Đăng xuất mọi thiết bị").click()
    expect(field("Mật khẩu")).to_be_visible()


if __name__ == "__main__":
    if os.environ.get("ACC_TEST_DISPOSABLE") != "1":
        raise SystemExit("Chỉ chạy với dữ liệu thử nghiệm riêng. Xem Acceptance.md.")
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(channel=os.getenv("ACC_TEST_BROWSER", "msedge"))
        try:
            exercise(
                browser.new_page(viewport={"width": 1366, "height": 900}),
                os.getenv("ACC_TEST_ADMIN", "admin"),
                os.environ["ACC_TEST_PASSWORD"],
            )
            print("AUTH / DASH / ADM OK")
        finally:
            browser.close()
