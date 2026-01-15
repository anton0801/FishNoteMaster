import SwiftUI
import Firebase
import FirebaseAuth

@main
struct FishNoteMasterApp: App {
    
    init() {
        FirebaseApp.configure()
        
        Auth.auth().signInAnonymously()
        
    }
    
    var body: some Scene {
        WindowGroup {
            SplashScreenView()
        }
    }
}
