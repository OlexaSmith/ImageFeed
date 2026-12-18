//
//  ImageFeedUITests.swift
//  ImageFeedUITests
//
//  Created by Olya on 02.10.2026.
//

import XCTest

class ImageFeedUITests: XCTestCase {
    private let app = XCUIApplication() // переменная приложения
    
    override func setUpWithError() throws {
        continueAfterFailure = false // настройка выполнения тестов, которая прекратит выполнения тестов, если в тесте что-то пошло не так
        
        app.launch() // запускаем приложение перед каждым тестом
    }
    
    func testAuth() throws {
        app.launchArguments = ["-resetAuth"]
        app.launch()
        let authButton = app.buttons["Authenticate"].firstMatch
        XCTAssertTrue(authButton.waitForExistence(timeout: 10))
        authButton.tap()
              
              let webView = app.webViews["UnsplashWebView"]
              
              XCTAssertTrue(webView.waitForExistence(timeout: 10))
        let anyText = webView.staticTexts.firstMatch
        XCTAssertTrue(anyText.waitForExistence(timeout: 20), "Страница не загрузилась")
              let loginTextField = webView.textFields.firstMatch
              XCTAssertTrue(loginTextField.waitForExistence(timeout: 10))
              
              loginTextField.tap()
              loginTextField.typeText("olyafli@yandex.ru")
        webView.tap()
              
              let passwordTextField = webView.secureTextFields.firstMatch
              XCTAssertTrue(passwordTextField.waitForExistence(timeout: 10))
              
              passwordTextField.tap()
       
              passwordTextField.typeText("gameofthethrones0906")
              webView.swipeUp()
              
              webView.buttons["Login"].tap()
        let continueButton = webView.buttons["Continue as Olga"]
        if continueButton.waitForExistence(timeout: 10) {
            continueButton.tap()
        }
        let tablesQuery = app.tables
          let cell = tablesQuery.children(matching: .cell).element(boundBy: 0)
          
          XCTAssertTrue(cell.waitForExistence(timeout: 15))
          }
       
       
 
    func testFeed() throws {
        app.launch()
        let tablesQuery = app.tables
        
           let cell = tablesQuery.children(matching: .cell).element(boundBy: 0)
        
           cell.swipeUp()
           
           sleep(2)
           
           let cellToLike = tablesQuery.children(matching: .cell).element(boundBy: 1)
           
           cellToLike.buttons["like button off"].tap()
           cellToLike.buttons["like button on"].tap()
           
           sleep(2)
           
           cellToLike.tap()
           
           sleep(2)
           
           let image = app.scrollViews.images.element(boundBy: 0)
           // Zoom in
           image.pinch(withScale: 3, velocity: 1) // zoom in
           // Zoom out
           image.pinch(withScale: 0.5, velocity: -1)
           
           let navBackButtonWhiteButton = app.buttons["nav back button white"]
           navBackButtonWhiteButton.tap()
       }
    
    func testProfile() throws {
        sleep(3)
            app.tabBars.buttons.element(boundBy: 1).tap()
           
            XCTAssertTrue(app.staticTexts["Olga B"].exists)
            XCTAssertTrue(app.staticTexts["@olexasmith"].exists)
            
            app.buttons["logout button"].tap()
        let alert = app.alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons["Да"].tap()
    }
}
