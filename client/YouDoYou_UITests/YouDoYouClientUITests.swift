import XCTest

final class YouDoYouClientUITests: XCTestCase {

  override func setUpWithError() throws {
    // Put setup code here. This method is called before the invocation of each test method in the class.

    // In UI tests it is usually best to stop immediately when a failure occurs.
    continueAfterFailure = false

    // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
  }

  override func tearDownWithError() throws {
    // Put teardown code here. This method is called after the invocation of each test method in the class.
  }

  @MainActor
  func testSignInAsTestUser() throws {
    let app = XCUIApplication()
    app.launch()

    let signInButton = app.buttons["Sign In as Test User"]
    XCTAssertTrue(signInButton.waitForExistence(timeout: 10))
    attachScreenshot(of: app, named: "1. Login")

    signInButton.tap()

    XCTAssertTrue(app.tabBars.buttons["Work"].waitForExistence(timeout: 10))
    attachScreenshot(of: app, named: "2. Work")
  }

  @MainActor
  private func attachScreenshot(of app: XCUIApplication, named name: String) {
    let attachment = XCTAttachment(screenshot: app.screenshot())
    attachment.name = name
    attachment.lifetime = .keepAlways
    add(attachment)
  }

  @MainActor
  func testLaunchPerformance() throws {
    // This measures how long it takes to launch your application.
    measure(metrics: [XCTApplicationLaunchMetric()]) {
      XCUIApplication().launch()
    }
  }
}
