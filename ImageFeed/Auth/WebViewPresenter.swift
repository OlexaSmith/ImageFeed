//
//  WebViewPresenter.swift
//  ImageFeed
//
//  Created by Olya on 13.12.2026.
//

import Foundation
public protocol WebViewPresenterProtocol {
    var view: WebViewViewControllerProtocol? { get set }
    
    func viewDidLoad()
    func didUpdateProgressValue(newValue: Double)
    func code(from url: URL) -> String?
}

final class WebViewPresenter: WebViewPresenterProtocol {
    weak var view: WebViewViewControllerProtocol?
    var authHelper: AuthHelperProtocol
    init(authHelper: AuthHelperProtocol = AuthHelper()) {
        self.authHelper = authHelper
    }
    
    
    func viewDidLoad() {
        guard let request = authHelper.authRequest() else {
            print("Auth request is nil")
            return }
        print("Loading URL: \(request.url?.absoluteString ?? "nil")")
        didUpdateProgressValue(newValue: 0)
        view?.load(request: request)
    }
    
    func didUpdateProgressValue(newValue: Double) {
        let newProgressValue = Float(newValue)
        view?.setProgressValue(newProgressValue)
        let shouldHideProgress = shouldHideProgress(for: newProgressValue)
        view?.setProgressHidden(shouldHideProgress)
    }
    func shouldHideProgress(for value: Float) -> Bool { abs(value - 1.0) <= 0.0001
    }
    
    func code(from url: URL) -> String? {
        authHelper.code(from: url)
    }
}
