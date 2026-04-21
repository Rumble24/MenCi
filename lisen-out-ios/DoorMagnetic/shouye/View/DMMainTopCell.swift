//
//  DMMainTopCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/11/29.
//

import UIKit
import AVKit

class DMMainTopCell: UICollectionViewCell {
    
    var model:DMBannerModel? {
        didSet {
            if model?.bannerType == "1" {
                self.player.isHidden = false
                let url = DMDomin + (model?.bannerImg ?? "")
                let asset = BMPlayerResource(url: URL(string: url)!)
                player.setVideo(resource: asset)
                player.pause()
            } else {
                self.player.isHidden = true
                imageView.setImageWithUrlStr(url: model?.bannerImg, placeholder: UIImage(named: "top_banner_bg.jpg"))
            }
        }
    }
    
    var scrollBlock:((Bool) -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        imageView.image = UIImage(named: "top_banner_bg.jpg")
           
        player.layer.cornerRadius = 5
        player.layer.masksToBounds = true
        player.delegate = self
        player.controlView.backButton.isHidden = true
        player.controlView.fullscreenButton.isHidden = true
        player.controlView.maskImageView.contentMode = .scaleAspectFill
        
        
        let bgView = DMBgView()
        bgView.backgroundColor = .white
        contentView.addSubview(bgView)
        bgView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.leading.equalToSuperview().offset(16)
            make.bottom.equalToSuperview().offset(-8)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        bgView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        bgView.addSubview(player)
        player.snp.makeConstraints { (make) in
            make.edges.equalToSuperview()
        }
        player.isHidden = true
        
        NotificationCenter.default.addObserver(self, selector: #selector(updateScenceDetail), name: Notification.Name(kVudioPause), object: nil)
    }
    
    @objc func updateScenceDetail() {
        player.pause()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var imageView = UIImageView(bgColor: .white, cornerRadius: 5)
    // 点击播放 还有旋转的时候 应该停止 转动
    var player = BMPlayer()
}


extension DMMainTopCell: BMPlayerDelegate {
    func bmPlayer(player: BMPlayer, playerStateDidChange state: BMPlayerState) {

    }
    func bmPlayer(player: BMPlayer, loadedTimeDidChange loadedDuration: TimeInterval, totalDuration: TimeInterval) {
        
    }
    func bmPlayer(player: BMPlayer, playTimeDidChange currentTime : TimeInterval, totalTime: TimeInterval) {
        
    }
    func bmPlayer(player: BMPlayer, playerIsPlaying playing: Bool) {
        if playing {
            scrollBlock?(false)
        }
    }
    func bmPlayer(player: BMPlayer, playerOrientChanged isFullscreen: Bool) {
        player.controlView.backButton.isHidden = !isFullscreen
    }
}
