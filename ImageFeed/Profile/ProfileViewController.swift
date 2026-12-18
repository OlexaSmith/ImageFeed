import UIKit
import Kingfisher
final class ProfileViewController: UIViewController, ProfileViewControllerProtocol {
    
    private var avatarImageView: UIImageView?
    private var nameLabel: UILabel?
    private var nicknameLabel: UILabel?
    private var descriptionLabel: UILabel?
    private var logoutButton: UIButton?
    var presenter: ProfilePresenterProtocol?
    private var profileImageServiceObserver: NSObjectProtocol?
    
    func configure(_ presenter: ProfilePresenterProtocol) {
        self.presenter = presenter
        self.presenter?.view = self
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(named: "ypBlack")
        setupAvatar()
        setupLabels()
        setupLogoutButton()       
        presenter?.viewDidLoad()
        
        profileImageServiceObserver = NotificationCenter.default.addObserver(forName: ProfileImageService.didChangeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            self.updateAvatar()
        }
        updateAvatar()
    }
    private func updateAvatar() {
        guard let profileImageURL = ProfileImageService.shared.avatarURL,
              let url = URL(string: profileImageURL)
        else { return }
        let placeholderImage = UIImage(systemName: "person.circle.fill")?.withTintColor(.lightGray, renderingMode: .alwaysOriginal)
        avatarImageView?.kf.setImage(with: url, placeholder: placeholderImage, options: [ .transition(.fade(1)), .cacheOriginalImage])
    }
   func updateProfileDetails(profile: Profile) {
        if profile.name.isEmpty {
            nameLabel?.text = "Имя не указано"
        } else {
            nameLabel?.text = profile.name
        }
        if profile.loginName.isEmpty {
            nicknameLabel?.text = "Никнейм не указан"
        } else {
            nicknameLabel?.text = profile.loginName
        }
        if let bio = profile.bio, !bio.isEmpty {
            descriptionLabel?.text = "Профиль не заполнен"
        } else {
            descriptionLabel?.text = profile.bio
        }
    }
    private func setupAvatar() {
        let avatarImage = UIImage(named: "avatar_pic")
        let imageView = UIImageView(image: avatarImage)
        imageView.layer.cornerRadius = 35
        imageView.clipsToBounds = true
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(imageView)
        
        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 32),
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            imageView.widthAnchor.constraint(equalToConstant: 70),
            imageView.heightAnchor.constraint(equalToConstant: 70)
        ])
        avatarImageView = imageView
    }
    
    private func setupLabels() {
        guard let avatarImageView = avatarImageView else { return }
        let name = UILabel()
        name.textColor = .white
        name.font = UIFont.systemFont(ofSize: 23, weight: .bold)
        
        name.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(name)
        
        NSLayoutConstraint.activate([
            name.topAnchor.constraint(equalTo: avatarImageView.bottomAnchor, constant: 8),
            name.leadingAnchor.constraint(equalTo: avatarImageView.leadingAnchor)])
        nameLabel = name
        
        let nickname = UILabel()
        nickname.text = ""
        nickname.textColor = UIColor(red: 174/255, green: 175/255, blue: 180/255, alpha: 1)
        nickname.font = UIFont.systemFont(ofSize: 13)
        
        nickname.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(nickname)
        
        NSLayoutConstraint.activate([
            nickname.topAnchor.constraint(equalTo: name.bottomAnchor, constant: 8),
            nickname.leadingAnchor.constraint(equalTo: avatarImageView.leadingAnchor)
        ])
        nicknameLabel = nickname
        
        let description = UILabel()
        description.text = ""
        description.textColor = .white
        description.font = UIFont.systemFont(ofSize: 13)
        
        description.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(description)
        
        NSLayoutConstraint.activate([
            description.topAnchor.constraint(equalTo: nickname.bottomAnchor, constant: 8),
            description.leadingAnchor.constraint(equalTo: avatarImageView.leadingAnchor)
        ])
        descriptionLabel = description
    }
    
    private func setupLogoutButton() {
        guard let avatarImageView = avatarImageView else { return }
        let image = SystemImages.logout
        let button = UIButton.systemButton(with: image!, target: self, action: #selector(didTapLogoutButton))
        button.tintColor = .red
        button.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(button)
        
        NSLayoutConstraint.activate([
            button.centerYAnchor.constraint(equalTo: avatarImageView.centerYAnchor),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            button.widthAnchor.constraint(equalToConstant: 44),
            button.heightAnchor.constraint(equalToConstant: 44)
        ])
        button.accessibilityIdentifier = "logout button"
        logoutButton = button
    }
    @objc private func didTapLogoutButton() {
        let alert = UIAlertController(title: "Пока, Пока", message: "Уверены, что хотите выйти?", preferredStyle: .alert)
        let yesAction = UIAlertAction(title: "Да", style: .destructive) { [weak self] _ in
            self?.presenter?.logout()
            self?.switchToAuthViewController()
        }
        let noAction = UIAlertAction(title: "Нет", style: .cancel)
        alert.addAction(yesAction)
        alert.addAction(noAction)
        present(alert, animated: true)
    }
  private func switchToAuthViewController() {
      guard let window = UIApplication.shared.connectedScenes
        .compactMap({ $0 as? UIWindowScene })
        .flatMap({ $0.windows })
        .first(where: { $0.isKeyWindow }) else { return }
      let splashViewController = SplashViewController()
      window.rootViewController = splashViewController
    }
}

