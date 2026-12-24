[btn addTarget:self action:@selector(onSubmit) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];

    self.status = [[UILabel alloc] initWithFrame:CGRectMake(24, 324, self.view.bounds.size.width - 48, 60)];
    self.status.textColor = [UIColor systemYellowColor];
    self.status.textAlignment = NSTextAlignmentCenter;
    self.status.numberOfLines = 0;
    [self.view addSubview:self.status];
}

- (void)onSubmit {
    NSString *key = [self.input.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    self.status.text = @"Đang kiểm tra...";
    __weak typeof(self) weakSelf = self;
    VerifyKey(key, ^(BOOL ok, NSString *msg) {
        if (ok) {
            [[NSUserDefaults standardUserDefaults] setObject:key forKey:@"vp4_saved_key"];
            gGateWindow.hidden = YES;
            gGateWindow = nil;
        } else {
            weakSelf.status.text = msg;
        }
    });
}
@end

static void ShowGateIfNeeded(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (gGateWindow) return;
        UIWindowScene *scene = nil;
        for (UIScene *s in [UIApplication sharedApplication].connectedScenes) {
            if ([s isKindOfClass:[UIWindowScene class]]) {
                scene = (UIWindowScene *)s;
                break;
            }
        }
        gGateWindow = scene ? [[UIWindow alloc] initWithWindowScene:scene]
                            : [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
        gGateWindow.windowLevel = UIWindowLevelAlert + 100;
        gGateWindow.rootViewController = [GateVC new];
        [gGateWindow makeKeyAndVisible];
    });
}

__attribute__((constructor))
static void GateInit(void) {
    [[NSNotificationCenter defaultCenter] addObserverForName:UIApplicationDidBecomeActiveNotification
                                                      object:nil
                                                       queue:[NSOperationQueue mainQueue]
                                                  usingBlock:^(NSNotification *note) {
        NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:@"vp4_saved_key"];
        if (saved.length == 0) {
            ShowGateIfNeeded();
            return;
        }
        VerifyKey(saved, ^(BOOL ok, NSString *msg) {
            if (!ok) ShowGateIfNeeded();
        });
    }];
}
