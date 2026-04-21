//
//  DMSceneEditCell.swift
//  DoorMagnetic
//
//  Created by rumble on 2023/12/17.
//

import UIKit
import MarqueeLabel

class DMSceneEditCell: UIView {

    var num:Int = 1

    override init(frame: CGRect) {
        super.init(frame: frame)
        
        backgroundColor = .white
        
        layer.cornerRadius = 5
        layer.masksToBounds = true
        
        addSubview(titleLabel)
        addSubview(subLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalToSuperview().offset(16)
        }
        subLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.equalTo(titleLabel.snp.trailing).offset(16)
            make.trailing.equalToSuperview().offset(-16)
        }
        
        titleLabel.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        subLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)
    }
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    lazy var titleLabel = UILabel(font: .boldSystemFont(ofSize: 16), textColor: .black)
    lazy var subLabel : UITextField = {
        let textField = UITextField()
        textField.textColor = .lightGray
        textField.font = .systemFont(ofSize: 12)
        textField.isEnabled = false
        return textField
    }()

    lazy var rowImage = UIImageView(image: UIImage.flipped(name: "me_arrow"))
    
    func addChooseNumView() {
        countLab.textAlignment = .center
        addSubview(lessBtn)
        addSubview(countLab)
        addSubview(addBtn)
        
        lessBtn.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalTo(countLab.snp.leading).offset(-3)
            make.width.height.equalTo(28)
        }
        countLab.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalTo(addBtn.snp.leading).offset(-3)
            make.width.equalTo(52)
            make.height.equalTo(28)
        }
        addBtn.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.equalToSuperview().offset(-16)
            make.width.height.equalTo(28)
        }
        setCountLabText()
    }
    
    func setCountLabText() {
        self.countLab.text = "\(num)"
    }
    
    
    private lazy var lessBtn = UIButton(
        title: "-",
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 15),
        bgColor: DMF5F5F5,
        cornerRadius: 3,
        target: self, action: #selector(lessBtnAction)
    )
    lazy var countLab = UILabel(font: .mediumFont(ofSize: 15), textColor: DM5390BC, bgColor: DMF5F5F5, cornerRadius: 3)
    private lazy var addBtn = UIButton(
        title: "+",
        titleColor: DM5390BC,
        font: UIFont.mediumFont(ofSize: 15),
        bgColor: DMF5F5F5,
        cornerRadius: 3,
        target: self, action: #selector(addBtnAction)
    )
    
    @objc func lessBtnAction() {
        subLabel.resignFirstResponder()
        if num == 1 {
            return
        }
        num = num - 1
        setCountLabText()
    }
    @objc func addBtnAction() {
        subLabel.resignFirstResponder()
        num = num + 1
        setCountLabText()
    }
}
