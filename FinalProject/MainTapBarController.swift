//
//  MainTapBarController.swift
//  FinalProject
//
//  Created by 김진우 on 6/13/25.
//

import UIKit

class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupTabBarItems()
        
        selectedIndex = 1
    }

    private func setupTabBarItems() {
        guard let items = self.viewControllers else { return }
        
        items[0].tabBarItem = UITabBarItem(
            title: "북마크",
            image: UIImage(systemName: "bookmark"),
            selectedImage: UIImage(systemName: "bookmark.fill")
        )
        
        items[1].tabBarItem = UITabBarItem(
            title: "홈",
            image: UIImage(systemName: "house"),
            selectedImage: UIImage(systemName: "house.fill")
        )

        items[2].tabBarItem = UITabBarItem(
            title: "설정",
            image: UIImage(systemName: "gearshape"),
            selectedImage: UIImage(systemName: "gearshape.fill")
        )
    }
}
