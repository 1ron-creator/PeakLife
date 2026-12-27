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
        app.launchArguments = ["-peaklife.reset", "YES"]
        app.launch()
        XCTAssertTrue(
            app.buttons["Continue"].waitForExistence(timeout: 30),
            "The onboarding screen did not appear"
        )
        waitForLayout()
        capture("01-onboarding")

        // Launch again with the onboarding flag set, so the app opens the tabs.
        app.terminate()
        app.launchArguments = ["-peaklife.reset", "YES", "-peaklife.onboarded", "YES"]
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

        // Open the profile sheet so the settings and name show in a shot too.
        app.tabBars.buttons["Home"].tap()
        let avatar = app.buttons["Open profile"]
        XCTAssertTrue(avatar.waitForExistence(timeout: 10), "The profile button did not appear")
        avatar.tap()
        waitForLayout()
        capture("07-profile")
    }

    /// Logs a meal, then relaunches the app and checks the meal is still there.
    func testMealSurvivesRelaunch() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-peaklife.reset", "YES", "-peaklife.onboarded", "YES"]
        app.launch()

        let foodTab = app.tabBars.buttons["Food"]
        XCTAssertTrue(foodTab.waitForExistence(timeout: 30), "The Food tab did not appear")
        foodTab.tap()

        let addDinner = app.buttons["Add food to Dinner"]
        XCTAssertTrue(addDinner.waitForExistence(timeout: 10), "The Dinner add button did not appear")
        addDinner.tap()

        // An empty name saves as "Quick meal". No typing, so the test is stable.
        let save = app.buttons["Save food"]
        XCTAssertTrue(save.waitForExistence(timeout: 10), "The save button did not appear")
        var attempts = 0
        while !save.isHittable && attempts < 3 {
            app.swipeUp()
            attempts += 1
        }
        save.tap()

        XCTAssertTrue(
            app.staticTexts["Quick meal"].waitForExistence(timeout: 10),
            "The meal did not show after saving"
        )

        // Relaunch without the clean-install flag. Saved data must come back.
        app.terminate()
        app.launchArguments = []
        app.launch()

        let foodAgain = app.tabBars.buttons["Food"]
        XCTAssertTrue(foodAgain.waitForExistence(timeout: 30), "The Food tab did not appear after relaunch")
        foodAgain.tap()

        XCTAssertTrue(
            app.staticTexts["Quick meal"].waitForExistence(timeout: 10),
            "The saved meal was lost after relaunch"
        )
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
