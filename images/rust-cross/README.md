# Rust Cross Docker Image

Helper image that contains cross compiler and tools to build Rust projects for different targets.

## Updating the Apple SDKs

Once a year, when App Store Connect asks for a newer Xcode SDK:

1. Download `Xcode_NN.N.xip` on the Mac.
2. Run `images/rust-cross/update-apple-sdk.sh Xcode_NN.N.xip <mac ssh host> <mcli target>`.
   It packs the macOS, iPhoneOS and iPhoneSimulator SDKs, uploads them and prints their versions and builds.
3. Set `DARWIN_SDK_VERSION` in the Dockerfile to the new macOS SDK version.
4. Point the three secrets (`DARWIN_SDK_URL`, `IOS_SDK_URL`, `IOS_SIMULATOR_SDK_URL`) at the new files.
5. In squallar, add the iPhoneOS SDK build row to `packaging/ios/Makefile` and the CoreUI strings to `squallar-car`, then pin the new image digest.
