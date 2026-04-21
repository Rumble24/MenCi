//
//  SLSlidePopView.swift
//  StarLive
//
//  Created by rumble on 2021/1/26.
//

import UIKit

enum SLSlidePopupViewBackgroundTapType {
    /// 点击消失
    case SLSlidePopupViewBackgroundTapTypeDismiss
    /// 点击无响应
    case SLSlidePopupViewBackgroundTapTypeNoResponse
    /// 点击透传下方，且不消失
    case SLSlidePopupViewBackgroundTapTypeThrough
}

class SLSlidePopView: UIView {

    var showBlock: (() -> ())?
    var dismissBlock: (() -> ())?
    /// 空白区域点击
    var emptyAreaBlock: (() -> ())?

    private weak var contentView: UIView?
    private weak var scrollView: UIScrollView?
    private var isDragScrollView: Bool = false
    private var lastTransitionY: CGFloat = 0
    private var shouldRecognizeSimultaneously: Bool = true

    var isOnlyDismiss: Bool = false

    /// 是否支持内容拖拽消失
    var contentDragDismissEnable: Bool {
        set {
            self.panGesture.isEnabled = newValue;
        }
        get {
            self.panGesture.isEnabled
        }
    }
    /// 是否有灰色蒙层
    var hasMaskBackgroundColor: Bool {
        set {
            self.backgroundColor = newValue ? UIColor(white: 0, alpha: 0.7) : .clear
        }
        get {
            return self.backgroundColor!.isEqual(UIColor(white: 0, alpha: 0.7))
        }
    }
    
    
    /// 生成 PopView
    /// - Parameters:
    ///   - frame: 需要计算好frame
    ///   - contentView: 默认设置0.8的透明度
    convenience init(frame: CGRect, contentView: UIView, shouldRecognizeSimultaneously: Bool = true, isShowBlur: Bool = true, blurEffect: UIBlurEffect.Style = .light, blurRadius: CGFloat = 0) {
        self.init(frame: frame)
        self.shouldRecognizeSimultaneously = shouldRecognizeSimultaneously
        self.contentView = contentView
        
        // 默认不展示内容视图
        var contentFrame = contentView.frame;
        contentFrame.origin.y = frame.size.height;
        self.contentView!.frame = contentFrame;
        self.addSubview(self.contentView!)
        
        self.addGestureRecognizer(tapGesture)
        self.addGestureRecognizer(panGesture)
        
        /// 毛玻璃
        if isShowBlur {
            let blurEffect = UIVisualEffectView(effect: UIBlurEffect(style: blurEffect))
            blurEffect.frame = contentView.bounds
            contentView.insertSubview(blurEffect, at: 0)
            
            if blurRadius > 0 {
                blurEffect.layer.cornerRadius = blurRadius
                blurEffect.layer.masksToBounds = true
            }
        }
        
        contentDragDismissEnable = true
        hasMaskBackgroundColor = false
        setBackgroundTap(backgroundTapType: .SLSlidePopupViewBackgroundTapTypeDismiss)
    }
    
    func addView(fromView: UIView) {
        fromView.addSubview(self)
    }
    
    func showFrom(fromView: UIView, completion: (() -> ())?, duration: Double = 0.25) {
        fromView.addSubview(self)
        showWithCompletion(completion: completion, duration: duration)
    }
    
    func showWithCompletion(completion: (() -> ())?, duration: Double = 0.25) {
        self.isHidden = false
        UIView.animate(withDuration: duration) {
            var frame = self.contentView!.frame;
            frame.origin.y = self.frame.size.height - frame.size.height;
            self.contentView!.frame = frame;
        } completion: { (state) in
            completion?()
            self.showBlock?()
        }
    }
    
    func dismiss(duration: Double = 0.25) {
        UIView.animate(withDuration: duration) {
            var frame = self.contentView!.frame;
            frame.origin.y = self.frame.size.height + 50;
            self.contentView!.frame = frame;
        } completion: { (state) in
            self.dismissBlock?()
            if self.isOnlyDismiss {
                self.isHidden = true
            } else {
                self.removeFromSuperview()
            }
        }
    }

    @objc func handleTapGesture(tapGesture: UITapGestureRecognizer) {
        let point = tapGesture.location(in: self.contentView)
        if !self.contentView!.layer.contains(point) && tapGesture.view == self {
            self.dismiss()
        }
    }
    
    @objc func handlePanGesture(panGesture: UIPanGestureRecognizer) {
        if contentView == nil {
            return
        }
        
        let translation = panGesture.translation(in: self.contentView)
        if (self.isDragScrollView) {
            // 当UIScrollView在最顶部时，处理视图的滑动
            if (self.scrollView!.contentOffset.y <= 0) {
                if (translation.y > 0) { // 向下拖拽
                    self.scrollView!.contentOffset = .zero;
                    self.scrollView!.panGestureRecognizer.isEnabled = false;
                    self.isDragScrollView = false;
                    
                    var contentFrame = self.contentView!.frame;
                    contentFrame.origin.y += translation.y;
                    self.contentView!.frame = contentFrame;
                }
            }
        }else {
            let contentM = (self.frame.size.height - self.contentView!.frame.size.height);
            
            if (translation.y > 0) { // 向下拖拽
                var contentFrame = self.contentView!.frame;
                contentFrame.origin.y += translation.y;
                self.contentView!.frame = contentFrame;
            }else if (translation.y < 0 && self.contentView!.frame.origin.y > contentM) { // 向上拖拽
                var contentFrame = self.contentView!.frame;
                contentFrame.origin.y = max((self.contentView!.frame.origin.y + translation.y), contentM)
                self.contentView!.frame = contentFrame;
            }
        }
        
        panGesture.setTranslation(.zero, in: self.contentView)
        
        if (panGesture.state == .ended) {
            let velocity = panGesture.velocity(in: self.contentView)
            
            self.scrollView?.panGestureRecognizer.isEnabled = true;
            
            // 结束时的速度>0 滑动距离> 5 且UIScrollView滑动到最顶部
            if (velocity.y > 0 && self.lastTransitionY > 5 && !self.isDragScrollView) {
                self.dismiss()
            }else {
                self.showWithCompletion(completion: nil)
            }
        }
        
        self.lastTransitionY = translation.y;
    }
    
    
    lazy var tapGesture: UITapGestureRecognizer = {
        let tapGesture = UITapGestureRecognizer.init(target: self, action: #selector(handleTapGesture(tapGesture:)))
        tapGesture.delegate = self
        return tapGesture
    }()
    lazy var panGesture: UIPanGestureRecognizer = {
        let panGesture = UIPanGestureRecognizer.init(target: self, action: #selector(handlePanGesture(panGesture:)))
        panGesture.delegate = self
        return panGesture
    }()
}

extension SLSlidePopView {
    func setBackgroundTap(backgroundTapType: SLSlidePopupViewBackgroundTapType) {
        switch backgroundTapType {
        case .SLSlidePopupViewBackgroundTapTypeDismiss:
            ///移除事件，加入点击消失事件
            self.tapGesture.removeTarget(nil, action: nil)
            self.tapGesture.addTarget(self, action: #selector(handleTapGesture(tapGesture:)))
            self.tapGesture.isEnabled = true;
            break
        case .SLSlidePopupViewBackgroundTapTypeNoResponse:
            ///移除事件，加入点击无反应事件，添加该事件的原因是为了不能让点击事件透过去
            self.tapGesture.removeTarget(nil, action: nil)
            self.tapGesture.addTarget(self, action: #selector(handleNoResponseTapGesture(tapGesture:)))
            self.tapGesture.isEnabled = true;
            break
        case .SLSlidePopupViewBackgroundTapTypeThrough:
            self.tapGesture.isEnabled = false;
            break
        }
        
    }
        
    @objc func handleNoResponseTapGesture(tapGesture: UITapGestureRecognizer) {
        self.emptyAreaBlock?()
    }
}

extension SLSlidePopView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if shouldRecognizeSimultaneously == false {
            return true
        }
        if (gestureRecognizer == self.panGesture) {
            var touchView = touch.view;
            while (touchView != nil) {
                if touchView?.isKind(of: UIScrollView.self) == true {
                    self.scrollView = touchView as? UIScrollView
                    self.isDragScrollView = true;
                    break;
                } else if (touchView == self.contentView) {
                    self.isDragScrollView = false;
                    break;
                }
                touchView = touchView?.next as? UIView
            }
        }
        return true;
    }
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if (gestureRecognizer == self.tapGesture) {
            let point = gestureRecognizer.location(in: self.contentView)
            if self.contentView!.layer.contains(point) && gestureRecognizer.view == self {
                return false
            }
        } else if (gestureRecognizer == self.panGesture) {
            return true;
        }
        return true;
    }
    
    // 是否与其他手势共存
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        if shouldRecognizeSimultaneously == false {
            return false
        }
        if (gestureRecognizer == self.panGesture) {
            if let scrolleGesClass = NSClassFromString("UIScrollViewPanGestureRecognizer"),
                otherGestureRecognizer.isKind(of: scrolleGesClass) {
                if otherGestureRecognizer.view?.isKind(of: UIScrollView.self) == true {
                    return true
                }
            } else if let panGesClass = NSClassFromString("UIPanGestureRecognizer"),
                otherGestureRecognizer.isKind(of: panGesClass) {
                if otherGestureRecognizer.view?.isKind(of: UIScrollView.self) == true {
                    return true
                }
            }
        }
        return false
    }
}
