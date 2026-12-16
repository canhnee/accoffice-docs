"""Exercise AUTH, DASH and ADM against a disposable local instance."""
import os
import secrets

from playwright.sync_api import expect, sync_playwright


def exercise(page, username, password):
    page.set_default_timeout(10000)

    def button(text):
        return page.get_by_role("button", name=text, exact=True)

    def field(text):
        return page.get_by_label(text, exact=True)

    def login(name, secret):
        field("Tên đăng nhập hoặc email").fill(name)
        field("Mật khẩu").fill(secret)
        button("Đăng nhập").click()
        page.wait_for_url("http://localhost:5173/")
        expect(page.get_by_text("Công cụ kế toán")).to_be_visible()

    page.goto("http://localhost:5173/admin")
    login(username, password)
    button("Ghim Thuế, MST và BHXH").click()
    page.reload()
    expect(button("Bỏ ghim Thuế, MST và BHXH")).to_be_visible()
    page.keyboard.press("Control+k")
    search = page.get_by_placeholder("Nhập tên công cụ…")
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
    page.get_by_role("link", name="Thuế, MST và BHXH", exact=True).click()
    expect(page.locator("select")).to_have_value(rate)
    page.get_by_role("link", name="Tổng quan").click()
    expect(page.locator("section").last.get_by_text("Thuế, MST và BHXH")).to_be_visible()
    button("Đăng xuất").click()

    page.set_viewport_size({"width": 375, "height": 812})
    login(name + "@example.org", initial)
    page.goto("http://localhost:5173/admin")
    expect(page.get_by_text("Công cụ kế toán")).to_be_visible()
    expect(page.get_by_text("Quản trị", exact=True)).to_have_count(0)
    expect(page.get_by_text("Đã ghim")).to_have_count(0)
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
