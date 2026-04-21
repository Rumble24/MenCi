//
//  DMChooseWeekday.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/24.
//


import UIKit

// postEditScene
class DMChooseWeekday: UIView {
    
    weak var popView: SLSlidePopView?
    
    var chooseIntResult: (([Int]) -> Void)?
    
    var chooseWeekday:[Int] = [] {
        didSet {
            for index in chooseWeekday {
                dataSource[index - 1].isChoose = true
            }
            collectionView.reloadData()
        }
    }
    
    let dataSource = [
        DMWeekdayModel(),
        DMWeekdayModel(),
        DMWeekdayModel(),
        DMWeekdayModel(),
        DMWeekdayModel(),
        DMWeekdayModel(),
        DMWeekdayModel()
    ]
    
    static func showChooseWeekday(chooseWeekday:[Int]) -> DMChooseWeekday {
        let h = 12 + 5 + 15 + CGFloat(40 * 7) + 48 + 10 + kAdaptTabHeight
        let content = DMChooseWeekday.init(frame: CGRect(x: 0, y: kScreenHeight - h, width: kScreenWidth, height: h))
        let popView = SLSlidePopView.init(frame: kScreenBounds, contentView: content)
        popView.contentDragDismissEnable = false
        popView.hasMaskBackgroundColor = true
        popView.setBackgroundTap(backgroundTapType: .SLSlidePopupViewBackgroundTapTypeNoResponse)
        popView.showFrom(fromView: getRootControllerView(), completion: nil)
        content.popView = popView
        content.chooseWeekday = chooseWeekday
        return content
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .white
        layer.mask = CALayer.dm_clipCornerLayer(corner: [.topLeft,.topRight], cornerRadius: kPopViewRadius, frame: self.bounds)
        
        addSubview(topLine)
        addSubview(collectionView)
        addSubview(okBtn)
        
        topLine.snp.makeConstraints { make in
            make.width.equalTo(100)
            make.height.equalTo(5)
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(12)
        }
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(okBtn.snp.top)
            make.top.equalToSuperview().offset(12 + 5 + 15)
        }

        okBtn.snp.makeConstraints { make in
            make.bottom.equalToSuperview().offset(-kAdaptTabHeight)
            make.centerX.equalToSuperview()
            make.width.equalTo(kScreenWidth - 32)
            make.height.equalTo(48)
        }

    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    lazy var topLine = UIView(bgColor: UIColor(hexString: "#5390BC", alpha: 0.3), cornerRadius: 2.5)

    lazy var collectionView : UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 0
        layout.minimumInteritemSpacing = 0
        layout.itemSize = CGSize(width: kScreenWidth - 32, height: 40)
        layout.scrollDirection = .vertical
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.layer.masksToBounds = false
        collectionView.isScrollEnabled = false
        collectionView.register(DMChooseWeekdayCell.self, forCellWithReuseIdentifier: "DMChooseWeekdayCell")
        if #available(iOS 11.0, *) {
            collectionView.contentInsetAdjustmentBehavior = .never
        }
        return collectionView
    }()
    
    private lazy var okBtn = UIButton(
        title: "comm_yes".localized,
        titleColor: .white,
        font: UIFont.mediumFont(ofSize: 13),
        bgColor: DM5390BC,
        cornerRadius: 5,
        target: self, action: #selector(okBtnAction)
    )
    
    @objc func okBtnAction() {
        var chooseArr:[Int] = []
        for item in dataSource {
            if item.isChoose {
                chooseArr.append(item.index!)
            }
        }
        popView?.dismiss()
        if chooseArr.count > 0 {
            chooseIntResult?(chooseArr)
        }
    }
}

extension DMChooseWeekday: UICollectionViewDelegate,UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataSource.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DMChooseWeekdayCell", for: indexPath) as! DMChooseWeekdayCell
        let model = dataSource[indexPath.row]
        model.index = indexPath.row + 1
        cell.model = model
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let model = dataSource[indexPath.row]
        model.isChoose = !model.isChoose
        collectionView.reloadData()
    }
}

class DMChooseWeekdayCell: UICollectionViewCell {
    
    var model: DMWeekdayModel? {
        didSet {
            if model?.isChoose == true {
                chooseImage.image = UIImage(named: "choose_voice_selected")
            } else {
                chooseImage.image = UIImage(named: "choose_voice_normal")
            }
            titleLabel.text = getWeekDay(row: model?.index)
        }
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(chooseImage)

        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
        }
        chooseImage.snp.makeConstraints { make in
            make.width.height.equalTo(20)
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-16)
        }
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    lazy var titleLabel = UILabel(font: .systemFont(ofSize: 18), textColor: DM0F0F0F)
    lazy var chooseImage = UIImageView(loacalImageStr: "password_hold")
}
