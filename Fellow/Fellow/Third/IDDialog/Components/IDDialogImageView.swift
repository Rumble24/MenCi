//
//  IDDialogImageView.swift
//  CLDialog
//
//  Created by darren on 2018/8/30.
//  Copyright © 2018年 陈亮陈亮. All rights reserved.
//

import UIKit

class IDDialogImageView: UIView {

    lazy var iconView: UIImageView = {
        let icon = UIImageView.init(frame: CGRect.zero)
        return icon
    }()
    lazy var msgLabel: UILabel = {
        let title = UILabel.init(frame: CGRect.zero)
        title.textAlignment = .center
        title.numberOfLines = 0
        title.font = UIFont.systemFont(ofSize: 14)
        return title
    }()
    lazy var leftBtn: UIButton = {
        let btn = UIButton.init(type: UIButton.ButtonType.system)
        btn.setTitleColor(.black, for: .normal)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 18)
        btn.addTarget(self, action: #selector(clickLeftbtn), for: .touchUpInside)
        return btn
    }()
    lazy var rightBtn: UIButton = {
        let btn = UIButton.init(type: UIButton.ButtonType.system)
        btn.titleLabel?.font = UIFont.systemFont(ofSize: 18)
        btn.addTarget(self, action: #selector(clickRightbtn), for: .touchUpInside)
        return btn
    }()
    lazy var lineViewRow: UIView = {
        let line = UIView.init(frame: CGRect.zero)
        line.backgroundColor = UIColor.groupTableViewBackground
        return line
    }()
    lazy var lineView: UIView = {
        let line = UIView.init(frame: CGRect.zero)
        line.backgroundColor = UIColor.groupTableViewBackground
        return line
    }()
    lazy var bottomView: UIView = {
        let bottom = UIView.init(frame: CGRect.zero)
        bottom.backgroundColor = UIColor.clear
        return bottom
    }()
    
    open var msg: String? {
        get { return self.msgLabel.text }
        set { self.msgLabel.text = newValue }
    }
    open var leftActionTitle: String? {
        get { return self.leftBtn.currentTitle }
        set { self.leftBtn.setTitle(newValue, for: .normal)  }
    }
    open var rightActionTitle: String? {
        get { return self.rightBtn.currentTitle }
        set { self.rightBtn.setTitle(newValue, for: .normal)  }
    }
    
    open var leftHandler: IDDialogLeftClouse?
    open var rightHandler: IDDialogRightClouse?
    
    var keyBoardHeight: CGFloat = 0
    
    var superWidth = kScreenWidth
    var superHeight = kScreenHeight
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        initView()
        initEventHendle()
    }
    func fitFont() {
        if kScreenWidth > 375 && UIDevice.current.orientation == .portrait {
            self.msgLabel.font = UIFont.systemFont(ofSize: 16)
            self.rightBtn.titleLabel?.font = UIFont.systemFont(ofSize: 17)
            self.leftBtn.titleLabel?.font = UIFont.systemFont(ofSize: 17)
        } else {
            self.msgLabel.font = UIFont.systemFont(ofSize: 14)
            self.rightBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
            self.leftBtn.titleLabel?.font = UIFont.systemFont(ofSize: 15)
        }
    }
    func initEventHendle() {
        ScreenTools.share.screenClouse = { [weak self] (orientation) in
            self?.setNeedsLayout()
        }
    }
    
    func initView() {
        self.layer.cornerRadius = 8
        self.backgroundColor = UIColor.white
        self.addSubview(self.iconView)
        self.addSubview(self.msgLabel)
        self.addSubview(self.lineViewRow)
        self.addSubview(self.bottomView)
        self.bottomView.addSubview(self.leftBtn)
        self.bottomView.addSubview(self.rightBtn)
        self.bottomView.addSubview(self.lineView)
    }
    
    @objc func clickLeftbtn() {
        if self.leftHandler != nil {
            self.leftHandler!()
        }
    }
    @objc func clickRightbtn() {
        if self.rightHandler != nil {
            self.rightHandler!()
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        self.fitFont()
        
        self.superWidth = kScreenWidth
        self.superHeight = kScreenHeight
        
        let constraintSize = CGSize(
            width: kDialogWidth - 20,
            height: self.superHeight - 150
        )
        var msgSize = self.msgLabel.sizeThatFits(constraintSize)
        if msgSize.height > constraintSize.height  {
            msgSize.height = constraintSize.height
        }
        self.msgLabel.preferredMaxLayoutWidth = kDialogWidth - 20
        
        self.iconView.frame = CGRect.init(x: 0.5*(kDialogWidth-36), y: 20, width: 36, height: 36)
        msgSize.height > 0 ? (self.msgLabel.frame = CGRect.init(x: 10, y: self.iconView.frame.maxY + 20, width: kDialogWidth-20, height: msgSize.height)):(self.msgLabel.frame = CGRect.zero)
        self.lineViewRow.frame = CGRect.init(x: 0, y: self.msgLabel.frame.maxY + 20, width: kDialogWidth, height: 1)
        self.bottomView.frame = CGRect.init(x: 0, y: self.lineViewRow.frame.maxY, width: kDialogWidth, height: 50)
        if self.leftActionTitle == nil || self.leftActionTitle?.count == 0 {
            self.leftBtn.frame = CGRect.zero
            self.lineView.frame = CGRect.zero
            self.rightBtn.frame = self.bottomView.bounds
            
            self.frame = CGRect.init(x: 0.5*(superWidth - kDialogWidth), y: 0.5*(superHeight - (self.bottomView.frame.maxY)), width: kDialogWidth, height: self.bottomView.frame.maxY)
            self.rightBtn.setTitleColor(IDDialogManager.share.mainColor, for: .normal)
            return
        }
        if self.rightActionTitle == nil || self.rightActionTitle?.count == 0 {
            self.rightBtn.frame = CGRect.zero
            self.lineView.frame = CGRect.zero
            self.leftBtn.frame = self.bottomView.bounds
            
            self.frame = CGRect.init(x: 0.5*(superWidth - kDialogWidth), y: 0.5*(superHeight - (self.bottomView.frame.maxY)), width: kDialogWidth, height: self.bottomView.frame.maxY)
            self.leftBtn.setTitleColor(IDDialogManager.share.mainColor, for: .normal)
            return
        }
        if self.rightActionTitle != nil && self.leftActionTitle != nil {
            self.leftBtn.frame = CGRect.init(x: 0, y: 0, width: kDialogWidth*0.5-0.5, height: self.bottomView.frame.height)
            self.rightBtn.frame = CGRect.init(x: kDialogWidth*0.5+0.5, y: 0, width: kDialogWidth*0.5-0.5, height: self.bottomView.frame.height)
            self.lineView.frame = CGRect.init(x: kDialogWidth*0.5-0.5, y: 0, width: 1, height: self.bottomView.frame.height)
        }
        self.frame = CGRect.init(x: 0.5*(superWidth - kDialogWidth), y: 0.5*(superHeight - (self.bottomView.frame.maxY)), width: kDialogWidth, height: self.bottomView.frame.maxY)
        self.rightBtn.setTitleColor(IDDialogManager.share.mainColor, for: .normal)
    }
}
