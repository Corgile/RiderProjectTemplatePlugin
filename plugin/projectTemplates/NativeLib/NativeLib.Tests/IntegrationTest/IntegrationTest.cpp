#include <gtest/gtest.h>
#include <NATIVELIB/NativeLib.h>

TEST(SmokeTest, GtestIsLinked)
{
    EXPECT_EQ(1 + 1, 2);
    EXPECT_TRUE(true);
}

TEST(SmokeTest, LibraryIsLinked)
{
    EXPECT_STREQ(NATIVELIB::Version(), "0.1.0");
}
