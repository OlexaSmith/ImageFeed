
import UIKit
import Kingfisher
final class SingleImageViewController: UIViewController {
    
    var imageURL: String? {
        didSet {
            guard isViewLoaded, let imageURL = imageURL, let url = URL(string: imageURL) else { return }
            loadImage(from: url)
        }
    }
    @IBOutlet var scrollView: UIScrollView!
    
    @IBOutlet var imageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        view.backgroundColor = UIColor(named: "ypBlack")
        scrollView.backgroundColor = UIColor(named: "ypBlack")
        imageView.backgroundColor = UIColor(named: "ypBlack")
        scrollView.minimumZoomScale = 0.1
        scrollView.maximumZoomScale = 1.25
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        if let imageURL = imageURL, let url = URL(string: imageURL) {
            loadImage(from: url)
        }
    }
    private func loadImage(from url: URL) {
        UIBlockingProgressHUD.show()
        imageView.kf.setImage(with: url) { [weak self] result in
            UIBlockingProgressHUD.dismiss()
            guard let self else { return }
            switch result {
            case .success(let imageResult):
                let image = imageResult.image
                self.imageView.frame = CGRect(origin: .zero, size: image.size)
                self.scrollView.contentSize = image.size
                let scaleWidth = self.scrollView.bounds.width / image.size.width
                let scaleHeight = self.scrollView.bounds.height / image.size.height
                let minScale = max(scaleWidth, scaleHeight)
                self.scrollView.minimumZoomScale = minScale
                self.scrollView.zoomScale = minScale
            case .failure(let error):
                print("Ошибка загрузки картинки: \(error)")
                self.showError()
            }
        }
    }
    func showError() {
        let alert = UIAlertController(title: "Что-то пошло не так", message: "Попробовать еще раз?", preferredStyle: .alert)
        let cancelAction = UIAlertAction(title: "Не надо", style: .cancel)
        let retryAction = UIAlertAction(title: "Повторить", style: .default) { [weak self] _ in
            guard let self = self, let imageURL = self.imageURL, let url = URL(string: imageURL) else { return }
            self.loadImage(from: url)
        }
        alert.addAction(cancelAction)
        alert.addAction(retryAction)
        present(alert, animated: true)
    }
    
    @IBAction func didTapBackButton() {
        dismiss(animated: true , completion: nil)
    }
    @IBAction func didTapShareButton(_sender: UIButton) {
        guard let image = imageView.image else { return }
        let share = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )
        present(share, animated: true, completion: nil)
    }
}
extension SingleImageViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }
}
