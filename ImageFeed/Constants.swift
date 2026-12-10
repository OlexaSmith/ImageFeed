
import UIKit

enum SystemImages {
    static let logout = UIImage(systemName: "ipad.and.arrow.forward")
}
enum Constants {
    static let accessKey = "Y-vVOfCz6Xm9mnW1Wz5GyK9HzIanhLAVTtL5sPBCd-A"
    static let secretKey = "yrhZN0hxhJg8JtId1-8s5eSET0EiGJjEAViCZ7toQDM"
    static let redirectURI = "urn:ietf:wg:oauth:2.0:oob"
    
    static let accessScope = "public+read_user+write_likes"
    
    static let defaultBaseURLString = "https://api.unsplash.com"
    }

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case delete = "DELETE"
}
