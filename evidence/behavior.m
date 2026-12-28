#import <Foundation/Foundation.h>
#import "IGListDiff.h"
#import "IGListIndexSetResult.h"

@interface IdentityModel : NSObject <IGListDiffable>
@property(nonatomic) NSInteger value;
@end
@implementation IdentityModel
- (id<NSObject>)diffIdentifier { return self; }
- (BOOL)isEqualToDiffableObject:(id<IGListDiffable>)object { return [self isEqual:object]; }
@end

@interface StableModel : NSObject <IGListDiffable>
@property(nonatomic) NSInteger identifier;
@property(nonatomic) NSInteger value;
@end
@implementation StableModel
- (id<NSObject>)diffIdentifier { return @(self.identifier); }
- (BOOL)isEqualToDiffableObject:(id<IGListDiffable>)object {
    return [(id)object isKindOfClass:[StableModel class]] && self.value == ((StableModel *)object).value;
}
@end

int main(void) {
    @autoreleasepool {
        IdentityModel *old = [IdentityModel new]; old.value = 1;
        IdentityModel *replacement = [IdentityModel new]; replacement.value = 2;
        IGListIndexSetResult *replaced = IGListDiff(@[old], @[replacement], IGListDiffEquality);
        printf("identity replacement: deletes=%lu inserts=%lu updates=%lu\n", (unsigned long)replaced.deletes.count, (unsigned long)replaced.inserts.count, (unsigned long)replaced.updates.count);
        if (replaced.deletes.count != 1 || replaced.inserts.count != 1 || replaced.updates.count != 0) return 1;
        old.value = 2;
        IGListIndexSetResult *reused = IGListDiff(@[old], @[old], IGListDiffEquality);
        printf("mutated reused instance: updates=%lu\n", (unsigned long)reused.updates.count);
        if (reused.hasChanges) return 2;
        StableModel *before = [StableModel new]; before.identifier = 7; before.value = 1;
        StableModel *after = [StableModel new]; after.identifier = 7; after.value = 2;
        IGListIndexSetResult *changed = IGListDiff(@[before], @[after], IGListDiffEquality);
        printf("stable identifier and changed value: deletes=%lu inserts=%lu updates=%lu\n", (unsigned long)changed.deletes.count, (unsigned long)changed.inserts.count, (unsigned long)changed.updates.count);
        if (changed.deletes.count != 0 || changed.inserts.count != 0 || changed.updates.count != 1) return 3;
    }
    return 0;
}
