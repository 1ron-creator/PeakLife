import XCTest

/// Opens every screen and saves a screenshot of each one.
/// The screenshots are attached to the test result, and the workflow
/// copies them out of the result bundle into the `screenshots` folder.
final class PeakLifeUITests: XCTestCase {

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testCaptureEveryScreen() throws {
        let app = XCUIApplication()

        // A fresh launch opens onboarding.
        app.launch()
        XCTAssertTrue(
            app.buttons["Continue"].waitForExistence(timeout: 30),
            "The onboarding screen did not appear"
        )
        waitForLayout()
        capture("01-onboarding")

        // Launch again with the onboarding flag set, so the app opens the tabs.
        app.terminate()
        app.launchArguments = ["-peaklife.onboarded", "YES"]
        app.launch()

        let tabs = [
            ("Home", "02-home"),
            ("Gym", "03-gym"),
            ("Sleep", "04-sleep"),
            ("Food", "05-food"),
            ("Progress", "06-progress")
        ]

        for (label, name) in tabs {
            let button = app.tabBars.buttons[label]
            XCTAssertTrue(
                button.waitForExistence(timeout: 30),
                "The \(label) tab did not appear"
            )
            button.tap()
            waitForLayout()
            capture(name)
        }
    }

    private func waitForLayout() {
        // Give the spring animations time to settle before the screenshot.
        Thread.sleep(forTimeInterval: 2.5)
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
