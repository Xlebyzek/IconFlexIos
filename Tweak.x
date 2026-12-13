#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>

@interface SBIconView : UIView
- (BOOL)isEditing;
@end

static CADisplayLink *iconFlexLink = nil;
static CFTimeInterval iconFlexStartTime = 0;

static void updateIconFlex(void) {
    Class iconViewClass = objc_getClass("SBIconView");
    if (!iconViewClass) return;

    CFTimeInterval elapsed = CACurrentMediaTime() - iconFlexStartTime;
    NSArray<UIScene *> *scenes = UIApplication.sharedApplication.connectedScenes.allObjects;

    for (UIScene *scene in scenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *windowScene = (UIWindowScene *)scene;

        for (UIWindow *window in windowScene.windows) {
            if (window.hidden) continue;

            NSMutableArray<UIView *> *stack = [NSMutableArray arrayWithObject:window];
            NSUInteger index = 0;

            while (stack.count > 0) {
                UIView *current = stack.lastObject;
                [stack removeLastObject];

                if ([current isKindOfClass:iconViewClass]) {
                    SBIconView *iconView = (SBIconView *)current;
                    BOOL editing = NO;
                    if ([iconView respondsToSelector:@selector(isEditing)]) {
                        editing = [iconView isEditing];
                    }

                    if (editing) {
                        if (!CGAffineTransformIsIdentity(iconView.transform)) {
                            iconView.transform = CGAffineTransformIdentity;
                        }
                    } else {
                        double phase = elapsed * 4.2 + (double)index * 0.55;
                        CGFloat bounceY = sin(phase) * 4.5;
                        CGFloat tilt = sin(phase * 0.5) * 0.08;
                        CGFloat pulse = 1.0 + 0.05 * cos(phase);

                        CGAffineTransform t = CGAffineTransformMakeTranslation(0, bounceY);
                        t = CGAffineTransformRotate(t, tilt);
                        t = CGAffineTransformScale(t, pulse, pulse);
                        iconView.transform = t;
                    }
                    index++;
                } else {
                    for (UIView *subview in current.subviews) {
                        [stack addObject:subview];
                    }
                }
            }
        }
    }
}

@interface IconFlexRunner : NSObject
+ (void)start;
+ (void)tick:(CADisplayLink *)link;
@end

@implementation IconFlexRunner
+ (void)start {
    if (iconFlexLink) return;
    iconFlexStartTime = CACurrentMediaTime();
    iconFlexLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(tick:)];
    if (@available(iOS 15.0, *)) {
        iconFlexLink.preferredFrameRateRange = CAFrameRateRangeMake(30, 60, 60);
    }
    [iconFlexLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

+ (void)tick:(CADisplayLink *)link {
    updateIconFlex();
}
@end

%hook SpringBoard
- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    [IconFlexRunner start];
}
%end
