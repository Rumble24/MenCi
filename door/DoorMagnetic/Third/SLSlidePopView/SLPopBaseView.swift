//
//  SLPopBaseView.swift
//  PopView
//
//  Created by weiwei.li on 2020/7/10.
//  Copyright © 2020 dd01.leo. All rights reserved.
//

import UIKit
import SnapKit

//活动类型弹窗，显示在最中间，从下到上

enum SLPopContainerStyle: Int {
    case activity
    case sheet
    case alert
    case dropAlert
    case top
}

class SLPopBaseView: UIView {
    static let containerTag = 1024
    /// 弹出方式，效果和 UIAlertController 一致
    open var style: SLPopContainerStyle { .activity }
    /// 动画时长
    open var animDuration: TimeInterval { 0.25 }
    /// 蒙版颜色
    open var bgBackgroudColor: UIColor = #colorLiteral(red: 0, green: 0, blue: 0, alpha: 0.6967860008) {
        didSet {
            bgView.backgroundColor = bgBackgroudColor
        }
    }
    /// 是否允许点击空白区域关闭弹窗
    open var isEnableTapDissmiss: Bool = true {
        didSet {
            bgView.isUserInteractionEnabled = isEnableTapDissmiss
        }
    }
    
    var dismissCompleted: (() -> ())?
    
    lazy var contentView: UIView = {
        let view = UIView()
        view.tag = SLPopBaseView.containerTag
        return view
    }()
    
    
    var preferredContentSize: CGSize = CGSize.zero {
        didSet {
            setFrame()
        }
    }
    
    var parentView: UIView? {
        didSet {
            self.removeFromSuperview()
            if let parentView = parentView {
                isHidden = true
                alpha = 0
                parentView.addSubview(self)
                self.snp.makeConstraints { (make) in
                    make.leading.trailing.top.bottom.equalTo(parentView)
                }
                updateContentViewConstraint(false)
            }
        }
    }
    
    private lazy var bgView: UIView  = {
        let view = UIView()
        view.isUserInteractionEnabled = true
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setInterFace()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    deinit {
        //Log.logInfo("\(self.nameOfClass) dealloc")
    }
    
    func setInterFace() {
        addSubview(bgView)
        bgView.backgroundColor = bgBackgroudColor
        bgView.snp.makeConstraints { (make) in
            make.leading.trailing.top.bottom.equalTo(self)
        }
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismiss))
        bgView.addGestureRecognizer(tap)
        isUserInteractionEnabled = true
        alpha = 0
        
        contentView.backgroundColor = #colorLiteral(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
        addSubview(contentView)
    }
    
    //子类实现
    func updateContentViewConstraint(_ isShow: Bool) {
        switch style {
        case .activity:
            contentView.snp.updateConstraints { (make) in
                make.centerY.equalTo(self).offset(isShow ? 0 : kScreenHeight)
            }
        case .sheet:
            contentView.snp.updateConstraints { (make) in
                make.bottom.equalTo(self).offset(isShow ? 0 : preferredContentSize.height)
            }
        case .top:
            contentView.snp.updateConstraints { (make) in
                make.top.equalTo(self).offset(isShow ? kAdaptNaviHeight : -preferredContentSize.height)
            }
        case .alert, .dropAlert:
            if isShow {
                return
            }
            contentView.center = self.parentView?.center ?? CGPoint.zero
        }
    }
}

extension SLPopBaseView {
    private func setFrame() {
        // contentview设置约束条件
        switch style {
        case .activity:
            contentView.snp.makeConstraints { (make) in
                make.centerX.equalTo(self)
                make.centerY.equalTo(self).offset(kScreenHeight)
                make.size.equalTo(preferredContentSize)
            }
        case .sheet:
            contentView.snp.makeConstraints { (make) in
                make.leading.trailing.equalToSuperview()
                make.bottom.equalToSuperview()
                make.height.equalTo(preferredContentSize.height)
            }
        case .top:
            contentView.snp.makeConstraints { (make) in
                make.centerX.equalTo(self)
                make.top.equalToSuperview()
                make.width.equalTo(preferredContentSize.width)
                make.height.equalTo(preferredContentSize.height)
            }
        case .alert:
            contentView.frame = CGRect(x: 0, y: 0, width: preferredContentSize.width, height: preferredContentSize.height)
        case .dropAlert:
            contentView.frame = CGRect(x: 0, y: 0, width: preferredContentSize.width, height: preferredContentSize.height)
        }
    }
    
    // 不传入view，加在window上面
    public func show(in view: UIView? = nil) {
        parentView = getCurrentView(view)
        show(true)
    }
    
    private func show(_ flag: Bool) {
        //由于一开始添加到view上，则需要先让其隐藏，所以show的时候，需要让其显示
        if flag {
            isHidden = false
            if parentView == nil {
                removeFromSuperview()
                return
            }
        } else {
            if superview == nil {
                return
            }
            
        }
        
        let alpha: CGFloat = flag ? 1 : 0
        layoutIfNeeded() //先调用一次，是因为用的是约束，不先调用，会出现从左上角拉升的动画效果 不好
        updateContentViewConstraint(flag)
        
        if style == .alert {
            alertAnimation(flag)
            return
        }
        
        if style == .dropAlert {
            dropAlertAnimation(flag)
            return
        }
        
        UIView.animate(withDuration: animDuration, delay: 0, options: [.curveEaseInOut], animations: {
            self.alpha = alpha
            self.layoutIfNeeded()
        }, completion: { finished in
            if flag {
                self.superview?.bringSubviewToFront(self)
            } else {
                self.parentView = nil
                self.dismissCompleted?()
                self.removeFromSuperview()
            }
        })
    }
    
    private func alertAnimation(_ flag: Bool) {
        let contentView = viewWithTag(SLPopBaseView.containerTag)
        if flag {
            contentView?.alpha = 0
            contentView?.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
            UIView.animate(withDuration: animDuration, delay: 0, options: [.curveEaseInOut], animations: {
                self.alpha = 1
                contentView?.alpha = 1
                contentView?.transform = .identity
                self.layoutIfNeeded()
                
            }, completion: { finished in
                self.superview?.bringSubviewToFront(self)
            })
        } else {
            UIView.animate(withDuration: animDuration, delay: 0, options: [.curveEaseInOut], animations: {
                self.alpha = 0
                contentView?.alpha = 0
                contentView?.transform = CGAffineTransform(scaleX: 0.6, y: 0.6)
                self.layoutIfNeeded()
            }, completion: { finished in
                self.parentView = nil
                self.dismissCompleted?()
                self.removeFromSuperview()
            })
        }
    }
    
    private func dropAlertAnimation(_ flag: Bool) {
        let contentView = viewWithTag(SLPopBaseView.containerTag)
        if flag {
            contentView?.alpha = 0
            let translation = CGAffineTransform(translationX: 0, y: -kScreenHeight)
            contentView?.transform = translation.rotated(by: CGFloat((20 * Double.pi / 180)))
            UIView.animate(withDuration: 1.0, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0, options: .curveEaseOut) {
                self.alpha = 1
                contentView?.alpha = 1
                contentView?.transform = .identity
                self.layoutIfNeeded()
            } completion: { (finished) in
                self.superview?.bringSubviewToFront(self)
            }
        } else {
            let translation = CGAffineTransform(translationX: 0, y: kScreenHeight)
            UIView.animate(withDuration: 1.0, delay: 0, usingSpringWithDamping: 1.0, initialSpringVelocity: 0, options: .curveLinear) {
                self.alpha = 0
                contentView?.alpha = 0
                contentView?.transform = translation.rotated(by: CGFloat(-(20 * Double.pi / 180)))
                self.layoutIfNeeded()
            } completion: { (finished) in
                self.parentView = nil
                self.dismissCompleted?()
                self.removeFromSuperview()
            }
        }
    }
    
    private func getCurrentView(_ view: UIView?) -> UIView {
        if let view = view {
            if view.next != nil,
               view.next?.isKind(of: UIViewController.self) == true {
                let responder = view.next as? UIViewController
                if responder?.isViewLoaded == false {
                    return UIApplication.shared.keyWindow ?? UIView()
                }
                return view
            }
        }
        return UIApplication.shared.keyWindow ?? UIView()
    }
    
    @objc func dismiss() {
        show(false)
    }
}
