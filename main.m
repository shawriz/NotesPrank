// Notes prank app — native UIKit (Objective-C)
#import <UIKit/UIKit.h>

static const double SPLASH_SECONDS = 1.3;   // first icon screen
static const double STUCK_SECONDS  = 1.8;   // "frozen" icon after Continue

static UIColor *Accent(void) {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *t) {
        return t.userInterfaceStyle == UIUserInterfaceStyleDark
            ? [UIColor colorWithRed:1.00 green:0.84 blue:0.04 alpha:1]
            : [UIColor colorWithRed:0.90 green:0.66 blue:0.00 alpha:1];
    }];
}

// ---------------------------------------------------------------- terms text
static NSArray<NSArray<NSString *> *> *Terms(void) {
    return @[
        @[@"1. Acceptance of Terms", @"By opening this app you agree to these Terms, whether you read them or not. **You did not read them.** We know. It's fine."],
        @[@"2. Licence to Use", @"Notes grants you a personal, non-transferable, non-exclusive and **slightly judgemental** licence to write things down."],
        @[@"3. Your Content", @"You keep full ownership of everything you write. Notes keeps the right to silently judge your shopping lists. **\"Milk, eggs, cake, cake, more cake\"** has been flagged for review."],
        @[@"4. Autocorrect", @"Notes is not responsible if autocorrect turns \"meeting at 5\" into **\"meeting at 5 ducks\"**. Please attend the ducks."],
        @[@"5. Privacy", @"This app collects zero data. It does, however, remember that one thing you typed at 3 AM. **Forever.** (It doesn't. Probably.)"],
        @[@"6. Battery Usage", @"Using this app may consume battery. The battery has agreed to this. You were not consulted."],
        @[@"7. Prohibited Uses", @"You may not use Notes to: (a) save your password as \"password123\"; (b) plan a surprise party for the person currently holding your phone; (c) write a breakup message longer than the relationship itself."],
        @[@"8. The Pigeon Clause", @"If a pigeon gains access to your device, **the pigeon is also bound by these Terms**. Notes will not negotiate with pigeons."],
        @[@"9. The Mother Clause", @"If your mother asks what you are writing, you must tell her the truth. This clause cannot be waived, appealed or ignored."],
        @[@"10. Study Plans", @"Notes is not liable for any exam where your note said **\"study tomorrow\"**. Tomorrow never came. Tomorrow never comes."],
        @[@"11. Updates", @"We may update these Terms at any time, usually when you are busy, out of storage, or on 2% battery."],
        @[@"12. Warranty", @"The app is provided \"as is\", \"as was\", and \"as it will be once it finishes loading\"."],
        @[@"13. Payment", @"Notes is free. However, by scrolling this far you now owe the developer **one (1) singara and one (1) cup of cha**. Payment is due on delivery."],
        @[@"14. Patience", @"Your use of this app includes a free trial of patience. **Your free trial is about to expire.**"],
        @[@"15. Governing Law", @"These Terms are governed by the laws of physics, except on Mondays, when nothing applies."],
        @[@"16. Termination", @"We may end your session at any time, for any reason, for no reason, **or right after you tap Continue**."],
        @[@"17. Severability", @"If any part of these Terms is found to be ridiculous, the remaining parts will remain equally ridiculous."],
        @[@"18. Contact Us", @"For questions, please write them in a note. We will never read it."],
    ];
}

static NSAttributedString *TermsText(void) {
    NSMutableAttributedString *s = [NSMutableAttributedString new];
    NSMutableParagraphStyle *ps = [NSMutableParagraphStyle new]; ps.lineSpacing = 2.5;
    NSMutableParagraphStyle *center = [NSMutableParagraphStyle new]; center.alignment = NSTextAlignmentCenter;
    UIColor *main = UIColor.labelColor, *sub = UIColor.secondaryLabelColor;

    [s appendAttributedString:[[NSAttributedString alloc] initWithString:@"Terms & Conditions\n"
        attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:17 weight:UIFontWeightBold], NSForegroundColorAttributeName:main}]];
    [s appendAttributedString:[[NSAttributedString alloc] initWithString:@"Last updated: just now · Version 26.0 (final_final_v3)\n"
        attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:12], NSForegroundColorAttributeName:sub}]];

    for (NSArray<NSString *> *t in Terms()) {
        [s appendAttributedString:[[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"\n%@\n", t[0]]
            attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:14 weight:UIFontWeightBold], NSForegroundColorAttributeName:main, NSParagraphStyleAttributeName:ps}]];
        NSArray<NSString *> *parts = [t[1] componentsSeparatedByString:@"**"];
        for (NSUInteger i = 0; i < parts.count; i++) {
            BOOL bold = (i % 2 == 1);
            [s appendAttributedString:[[NSAttributedString alloc] initWithString:parts[i]
                attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:14 weight:bold ? UIFontWeightSemibold : UIFontWeightRegular],
                             NSForegroundColorAttributeName:bold ? main : sub, NSParagraphStyleAttributeName:ps}]];
        }
        [s appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n" attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:6]}]];
    }
    [s appendAttributedString:[[NSAttributedString alloc] initWithString:@"\n— End of Terms. Congratulations, you are the first person ever to reach this point. —"
        attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:12], NSForegroundColorAttributeName:sub, NSParagraphStyleAttributeName:center}]];
    return s;
}

// ---------------------------------------------------------------- main screen
@interface PrankVC : UIViewController
@property (nonatomic, strong) UIView *stage;
@property (nonatomic, strong) UITextView *terms;
@property (nonatomic) BOOL closing;
@end

@implementation PrankVC

- (UIStatusBarStyle)preferredStatusBarStyle { return UIStatusBarStyleDefault; }

- (UIImageView *)iconOfSize:(CGFloat)size {
    UIImageView *v = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"NotesIcon.png"]];
    v.contentMode = UIViewContentModeScaleAspectFit;
    v.translatesAutoresizingMaskIntoConstraints = NO;
    [v.widthAnchor constraintEqualToConstant:size].active = YES;
    [v.heightAnchor constraintEqualToConstant:size].active = YES;
    return v;
}

- (void)newStage {
    [self.stage removeFromSuperview];
    self.stage = [UIView new];
    self.stage.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.stage];
    [NSLayoutConstraint activateConstraints:@[
        [self.stage.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.stage.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.stage.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.stage.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]]];
}

- (UIImageView *)showCenterIcon {
    [self newStage];
    UIImageView *icon = [self iconOfSize:112];
    [self.stage addSubview:icon];
    [icon.centerXAnchor constraintEqualToAnchor:self.stage.centerXAnchor].active = YES;
    [icon.centerYAnchor constraintEqualToAnchor:self.stage.centerYAnchor].active = YES;
    return icon;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.systemBackgroundColor;   // follows light / dark mode

    // 1. Splash
    UIImageView *icon = [self showCenterIcon];
    icon.alpha = 0; icon.transform = CGAffineTransformMakeScale(0.55, 0.55);
    [UIView animateWithDuration:0.55 delay:0.05 usingSpringWithDamping:0.62 initialSpringVelocity:0.6 options:0 animations:^{
        icon.alpha = 1; icon.transform = CGAffineTransformIdentity;
    } completion:nil];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(SPLASH_SECONDS * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [self showWelcome]; });
}

// 2. Welcome + fake terms
- (void)showWelcome {
    [self newStage];
    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;

    UIImageView *icon = [self iconOfSize:78];

    UILabel *title = [UILabel new];
    NSMutableAttributedString *tt = [[NSMutableAttributedString alloc] initWithString:@"Welcome to "
        attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:32 weight:UIFontWeightHeavy], NSForegroundColorAttributeName:UIColor.labelColor}];
    [tt appendAttributedString:[[NSAttributedString alloc] initWithString:@"Notes"
        attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:32 weight:UIFontWeightHeavy], NSForegroundColorAttributeName:Accent()}]];
    title.attributedText = tt; title.textAlignment = NSTextAlignmentCenter; title.adjustsFontSizeToFitWidth = YES;

    UILabel *lead = [UILabel new];
    lead.text = @"Before you begin, please read and accept our very serious Terms & Conditions.";
    lead.font = [UIFont systemFontOfSize:15]; lead.textColor = UIColor.secondaryLabelColor;
    lead.numberOfLines = 0; lead.textAlignment = NSTextAlignmentCenter;

    UITextView *terms = [UITextView new];
    terms.editable = NO; terms.selectable = NO;
    terms.backgroundColor = UIColor.secondarySystemBackgroundColor;
    terms.layer.cornerRadius = 16; terms.layer.cornerCurve = kCACornerCurveContinuous;
    terms.textContainerInset = UIEdgeInsetsMake(18, 14, 22, 14);
    terms.attributedText = TermsText();
    terms.showsVerticalScrollIndicator = YES;
    self.terms = terms;

    UILabel *fine = [UILabel new];
    fine.text = @"By tapping Continue you agree to all of the above, including the pigeon part.";
    fine.font = [UIFont systemFontOfSize:11.5]; fine.textColor = UIColor.secondaryLabelColor;
    fine.numberOfLines = 0; fine.textAlignment = NSTextAlignmentCenter;

    UIButton *go = [UIButton buttonWithType:UIButtonTypeSystem];
    [go setTitle:@"Tap to Continue" forState:UIControlStateNormal];
    [go setTitleColor:UIColor.blackColor forState:UIControlStateNormal];
    go.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    go.backgroundColor = Accent();
    go.layer.cornerRadius = 14; go.layer.cornerCurve = kCACornerCurveContinuous;
    [go addTarget:self action:@selector(tapContinue) forControlEvents:UIControlEventTouchUpInside];

    NSArray *all = @[icon, title, lead, terms, fine, go];
    for (UIView *v in all) { v.translatesAutoresizingMaskIntoConstraints = NO; [self.stage addSubview:v]; }

    UILayoutGuide *col = [UILayoutGuide new];
    [self.stage addLayoutGuide:col];
    NSLayoutConstraint *maxW = [col.widthAnchor constraintLessThanOrEqualToConstant:520];
    NSLayoutConstraint *fillW = [col.widthAnchor constraintEqualToAnchor:safe.widthAnchor constant:-48];
    fillW.priority = UILayoutPriorityDefaultHigh;

    [NSLayoutConstraint activateConstraints:@[
        maxW, fillW,
        [col.centerXAnchor constraintEqualToAnchor:safe.centerXAnchor],
        [col.widthAnchor constraintLessThanOrEqualToAnchor:safe.widthAnchor constant:-48],

        [icon.topAnchor constraintEqualToAnchor:safe.topAnchor constant:22],
        [icon.centerXAnchor constraintEqualToAnchor:col.centerXAnchor],

        [title.topAnchor constraintEqualToAnchor:icon.bottomAnchor constant:14],
        [title.leadingAnchor constraintEqualToAnchor:col.leadingAnchor],
        [title.trailingAnchor constraintEqualToAnchor:col.trailingAnchor],

        [lead.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:8],
        [lead.leadingAnchor constraintEqualToAnchor:col.leadingAnchor],
        [lead.trailingAnchor constraintEqualToAnchor:col.trailingAnchor],

        [terms.topAnchor constraintEqualToAnchor:lead.bottomAnchor constant:20],
        [terms.leadingAnchor constraintEqualToAnchor:col.leadingAnchor],
        [terms.trailingAnchor constraintEqualToAnchor:col.trailingAnchor],

        [fine.topAnchor constraintEqualToAnchor:terms.bottomAnchor constant:14],
        [fine.leadingAnchor constraintEqualToAnchor:col.leadingAnchor],
        [fine.trailingAnchor constraintEqualToAnchor:col.trailingAnchor],

        [go.topAnchor constraintEqualToAnchor:fine.bottomAnchor constant:12],
        [go.leadingAnchor constraintEqualToAnchor:col.leadingAnchor],
        [go.trailingAnchor constraintEqualToAnchor:col.trailingAnchor],
        [go.heightAnchor constraintEqualToConstant:54],
        [go.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-14],
    ]];

    // gentle rise-in animation
    [all enumerateObjectsUsingBlock:^(UIView *v, NSUInteger i, BOOL *stop) {
        v.alpha = 0; v.transform = CGAffineTransformMakeTranslation(0, 18);
        [UIView animateWithDuration:0.5 delay:0.04 * i options:UIViewAnimationOptionCurveEaseOut animations:^{
            v.alpha = 1; v.transform = CGAffineTransformIdentity;
        } completion:nil];
    }];
}

- (void)traitCollectionDidChange:(UITraitCollection *)previous {
    [super traitCollectionDidChange:previous];
    if (self.terms.superview) self.terms.attributedText = TermsText();   // re-colour text on light/dark switch
}

// 3. Stuck on icon, then 4. popup
- (void)tapContinue {
    [self showCenterIcon];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(STUCK_SECONDS * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIAlertController *a = [UIAlertController alertControllerWithTitle:@"“Notes” Is Not Responding"
            message:@"Would you like to wait for it to respond, or close it?" preferredStyle:UIAlertControllerStyleAlert];
        [a addAction:[UIAlertAction actionWithTitle:@"Wait" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { [self closeApp]; }]];
        UIAlertAction *close = [UIAlertAction actionWithTitle:@"Close" style:UIAlertActionStyleDefault handler:^(UIAlertAction *x) { [self closeApp]; }];
        [a addAction:close];
        a.preferredAction = close;
        [self presentViewController:a animated:YES completion:nil];
    });
}

// 5. Close for real: go back to the home screen, then quit
- (void)closeApp {
    if (self.closing) return;
    self.closing = YES;
    UIApplication *app = UIApplication.sharedApplication;
    SEL suspend = NSSelectorFromString(@"suspend");
    if ([app respondsToSelector:suspend]) {
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
        [app performSelector:suspend];
#pragma clang diagnostic pop
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ exit(0); });
    } else {
        [UIView animateWithDuration:0.35 animations:^{
            self.view.transform = CGAffineTransformMakeScale(0.1, 0.1); self.view.alpha = 0;
        } completion:^(BOOL f) { exit(0); }];
    }
}
@end

// ---------------------------------------------------------------- scene + app
@interface SceneDelegate : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end
@implementation SceneDelegate
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)opts {
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    self.window.rootViewController = [PrankVC new];
    [self.window makeKeyAndVisible];
}
// Leaving the app at any point quits it, so every open starts from the beginning
- (void)sceneDidEnterBackground:(UIScene *)scene { exit(0); }
@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@end
@implementation AppDelegate
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o { return YES; }
- (UISceneConfiguration *)application:(UIApplication *)a configurationForConnectingSceneSession:(UISceneSession *)s options:(UISceneConnectionOptions *)o {
    UISceneConfiguration *c = [[UISceneConfiguration alloc] initWithName:@"Default" sessionRole:s.role];
    c.delegateClass = SceneDelegate.class;
    return c;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool { return UIApplicationMain(argc, argv, nil, NSStringFromClass(AppDelegate.class)); }
}
