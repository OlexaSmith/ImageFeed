//
//  ProfilePresenter.swift
//  ImageFeed
//
//  Created by Olya on 15.12.2026.
//

import Foundation
protocol ProfileViewControllerProtocol: AnyObject {
    var presenter: ProfilePresenterProtocol? { get set }
    
    func updateProfileDetails(profile: Profile)
}

protocol ProfilePresenterProtocol {
    var view: ProfileViewControllerProtocol? { get set }
    func viewDidLoad()
    func logout()
}

final class ProfilePresenter: ProfilePresenterProtocol {
    weak var view: ProfileViewControllerProtocol?
    
    private let profileService: ProfileService
    private let profileLogoutService: ProfileLogoutService
    
    init(profileService: ProfileService = .shared, profileLogoutService: ProfileLogoutService = .shared) {
        self.profileService = profileService
        self.profileLogoutService = profileLogoutService
    }
    
    func viewDidLoad() {
        if let profile = profileService.profile {
            view?.updateProfileDetails(profile: profile)
        }
    }
    func logout() {
        profileLogoutService.logout()
    }
}
