#import <UIKit/UIKit.h>
#import <QuartzCore/CADisplayLink.h>

@interface SBIconView : UIView
@property (nonatomic, assign, getter=isEditing) BOOL editing;
@end

static NSMutableDictionary<NSValue *, CADisplayLink *> *flexLinks;
static NSMutableArray *activeAnimators;

static void FlexStopForView(UIView *view) {
    if (!view) return;
    NSValue *key = [NSValue valueWithNonretainedObject:view];
    CADisplayLink *link = flexLinks[key];
    if (link) {
        [link invalidate];
        [flexLinks removeObjectForKey:key];
    }
    view.transform = CGAffineTransformIdentity;
}

@interface FlexAnimator : NSObject
@property (nonatomic, weak) UIView *targetView;
@property (nonatomic, assign) CGFloat phaseOffset;
- (void)tick:(CADisplayLink *)link;
@end

@implementation FlexAnimator
- (void)tick:(CADisplayLink *)link {
    UIView *v = self.targetView;
    if (!v || !v.window || v.hidden || v.alpha < 0.05) {
        if (v) FlexStopForView(v);
        return;
    }

    SBIconView *iconView = [v isKindOfClass:[SBIconView class]] ? (SBIconView *)v : nil;
    if (iconView && iconView.isEditing) {
        v.transform = CGAffineTransformIdentity;
        return;
    }

    CFTimeInterval t = CACurrentMediaTime() * 14.0 + self.phaseOffset;

    CGFloat bounceY = -fabs(sin(t)) * 6.0;
    CGFloat scale   = 1.0 + 0.08 * fabs(sin(t));
    CGFloat angle   = sin(t * 0.5) * 0.14;

    CGAffineTransform tr = CGAffineTransformIdentity;
    tr = CGAffineTransformTranslate(tr, 0, bounceY);
    tr = CGAffineTransformRotate(tr, angle);
    tr = CGAffineTransformScale(tr, scale, scale);
    v.transform = tr;
}
@end

static void FlexStartForView(UIView *view) {
    if (!view) return;
    if (!flexLinks) flexLinks = [NSMutableDictionary dictionary];
    if (!activeAnimators) activeAnimators = [NSMutableArray array];

    NSValue *key = [NSValue valueWithNonretainedObject:view];
    if (flexLinks[key]) return;

    CGFloat offset = (view.frame.origin.x * 0.015) + (view.frame.origin.y * 0.01);

    FlexAnimator *anim = [[FlexAnimator alloc] init];
    anim.targetView = view;
    anim.phaseOffset = offset;
    [activeAnimators addObject:anim];

    CADisplayLink *link = [CADisplayLink displayLinkWithTarget:anim selector:@selector(tick:)];
    if (@available(iOS 15.0, *)) {
        link.preferredFrameRateRange = CAFrameRateRangeMake(30, 60, 60);
    }
    [link addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    flexLinks[key] = link;
}

%hook SBIconView

- (void)didMoveToWindow {
    %orig;
    if (self.window) {
        FlexStartForView(self);
    } else {
        FlexStopForView(self);
    }
}

- (void)dealloc {
    FlexStopForView(self);
    %orig;
}

%end
