load("@aspect_bazel_lib//lib/private:repo_utils.bzl", "repo_utils")
load("//lib:repo_utils.bzl", "download_toolchain_binary")

# version=https://dl.k8s.io/release/stable.txt
# https://dl.k8s.io/release/${version}/bin/darwin/arm64/kubectl https://dl.k8s.io/release/${version}/bin/darwin/arm64/kubectl.sha256
# https://dl.k8s.io/release/${version}/bin/darwin/amd64/kubectl https://dl.k8s.io/release/${version}/bin/darwin/amd64/kubectl.sha256
# https://dl.k8s.io/release/${version}/bin/linux/arm64/kubectl https://dl.k8s.io/release/${version}/bin/linux/arm64/kubectl.sha256
# https://dl.k8s.io/release/${version}/bin/linux/amd64/kubectl https://dl.k8s.io/release/${version}/bin/linux/amd64/kubectl.sha256

_binaries = {
    "1.38.0": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.38.0/bin/darwin/amd64/kubectl", "6794699814a5bb1f461b8ce06b6c4edde128273810d683032be8a2a752496f68"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.38.0/bin/darwin/arm64/kubectl", "6a684d35df8804a63611144380b918cbcc0874a316f0c41917fbb1c167b2b978"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.38.0/bin/linux/amd64/kubectl", "1926169e7cc6b4db41157ea544fb523ef2bf610602d2685839e5628fea9c6cdd"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.38.0/bin/linux/arm64/kubectl", "221b7e17e75568a6b65f8c73e8c2db5392784c0083328b83e9c80e603817eee0"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.38.0/bin/windows/amd64/kubectl.exe", "c3e0e4e867cb37aa0e84cb40d7a371701381d9d456798d5fa723dc3b440fbd63"),
    },
    "1.37.4": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.37.4/bin/darwin/amd64/kubectl", "c05ca5243893c412800aae8f5fbec76408775bc4df5bff20c0d174cc8a51f410"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.37.4/bin/darwin/arm64/kubectl", "8d1fa50cc2f7d4bce004a0fd91c3e4d25cb4f8af4ba72c0ca2f6087c594b4e70"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.37.4/bin/linux/amd64/kubectl", "dbb78632a3ce9f64c5dbe98bf4200d3063ef67f806745cdf95caf0e1497f4ca8"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.37.4/bin/linux/arm64/kubectl", "266da77a984d697e61062c7e37ddfee81b95804913ea7e564a9188a04784d871"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.37.4/bin/windows/amd64/kubectl.exe", "f167b827e2592ab050128d6d73c6d369fad6e6092b89c27ef1c48b923688acee"),
    },
    "1.37.3": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.37.3/bin/darwin/amd64/kubectl", "82db1bc2b466e9f46ed36d609d8c10523a425664e6e648a666df252b9502fe9e"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.37.3/bin/darwin/arm64/kubectl", "7ac1234e7731e902e5ab2153e2ed29bbe7abddd7b0be5ffd94afb7df47da8f27"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.37.3/bin/linux/amd64/kubectl", "9a1b55af2795b25dd288dbef62387db9b5530087ab918d28c6ad067f2e3cb07c"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.37.3/bin/linux/arm64/kubectl", "da160b41491cc5c5e575d78bb665810fb900f70fad666d834094b24ec56d304f"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.37.3/bin/windows/amd64/kubectl.exe", "98ee2ce86421b2e2ff24b4d3c081883487694371b8ca2e40e125f413677a5337"),
    },
    "1.37.2": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.37.2/bin/darwin/amd64/kubectl", "88379aff5c8111de6be0a394adffba2819e44cde269f3ab23cef76de1a48eaa8"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.37.2/bin/darwin/arm64/kubectl", "55701af0d51815ee335f240e48acf0959c3c23017ed3fa816e880c4a92bae581"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.37.2/bin/linux/amd64/kubectl", "c04487523e7aa7d1493f7808174c899db93d7a9cf57531420cd76b9bd415f8f4"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.37.2/bin/linux/arm64/kubectl", "fcc16f63186659d9722014b7e02d5fdd2d4e669cb8c0ab66365d7d3b8ba03509"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.37.2/bin/windows/amd64/kubectl.exe", "1691938f7de0e931969f9968c3601cf32d6b0d573573afb4ce471f3d28f51984"),
    },
    "1.37.1": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.37.1/bin/darwin/amd64/kubectl", "6851381c486ff6edd691623e3d65c87cb9a5b02887ff8fbbb38d8a031b748387"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.37.1/bin/darwin/arm64/kubectl", "fd65982c97ddad3106754b69ffa196d0e543aa591930ae52aed1adfb92f8c77f"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.37.1/bin/linux/amd64/kubectl", "65691ff77eb6fa44c908b77a1082c9f092c3b9733b5cefabec0d1104890e21a8"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.37.1/bin/linux/arm64/kubectl", "ff749f4b78d9c4f1ec87307df9b50119ed819e2094aa9810cb9acffc3286c8c7"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.37.1/bin/windows/amd64/kubectl.exe", "14b93c4916a6f37a06fbc1f46b0a1d2404c4f9741be09f00d6caf8af3b05f1d3"),
    },
    "1.37.0": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.37.0/bin/darwin/amd64/kubectl", "d5276c0f4fde77fc446070290f345944a7f1fda153df6b960e5fde93b7a9bccd"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.37.0/bin/darwin/arm64/kubectl", "583beedaebe422e71d3f1a96acef8b1fef86ea2f09a45ad01aa6c9ce287c1380"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.37.0/bin/linux/amd64/kubectl", "6129359f4e1f3848a5572ccb0b26cf28b8ca08cef38c95a765b2f64a2c961a2f"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.37.0/bin/linux/arm64/kubectl", "922df28df248cc00a9e025f947704f1d1482de64ece54cfe57e61f19eaf1eef3"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.37.0/bin/windows/amd64/kubectl.exe", "4721b614a67bb4932a0369e61f4a323d8c6ca00943d3a2ff14837c124da06f0e"),
    },
    "1.36.8": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.36.8/bin/darwin/amd64/kubectl", "3266fe6a3af0e866d93ec3d81fe2d46b75469f673d03054911918f9f2e7623fd"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.36.8/bin/darwin/arm64/kubectl", "b25a51b25b06b80e594916ed7eea9011db3847f10cd12e1c9bf7010084961fb8"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.36.8/bin/linux/amd64/kubectl", "ce77dd448bc306a1dee7b5913fa805b2dd1d6039340b8032b17be1b1c0c79f4d"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.36.8/bin/linux/arm64/kubectl", "3ad73beb978d0457a1f5368c79dd8bbc0b2205bce24ed74c7a14c305bb7b7beb"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.36.8/bin/windows/amd64/kubectl.exe", "e6674d529c08c2baa4dd92e37e4911f673d354c444e92337728b688e026632e5"),
    },
    "1.36.7": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.36.7/bin/darwin/amd64/kubectl", "ca582ece9c1156578698c903ea6c3da015da753b3206e1274cbaa2be86d1545b"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.36.7/bin/darwin/arm64/kubectl", "a6d4cd1d1b3806b152595637d3925f9cf349ce40e1809298829aba7670f6d4e9"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.36.7/bin/linux/amd64/kubectl", "b08f96b43904747897fe569b3c51056b00ddfc67847f6db1bf9fe0c9583a2d26"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.36.7/bin/linux/arm64/kubectl", "4e83edb4cc75beae9dc7cfb42be71899d5397a7b6a2384fbe1ae163d4f544aaf"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.36.7/bin/windows/amd64/kubectl.exe", "68d9e76bca751214a5757a6903b24e490e448f6510fc8a47906b787c98823e0a"),
    },
    "1.36.6": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.36.6/bin/darwin/amd64/kubectl", "2e22d382f2423c88d9d076246f860bb3d5c743dd279ca63e113474bb88382426"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.36.6/bin/darwin/arm64/kubectl", "1cf735c3d35ccfec28d0618784cb06a4614d2c42aade28b6be0eab76a2ffb623"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.36.6/bin/linux/amd64/kubectl", "29818b6729dc9262b692307470d0558d027725e738be5dd47c760261868a2634"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.36.6/bin/linux/arm64/kubectl", "35507ef408c3d38849e5d3203e18f8e861db822aa664101a9ced0869edd06046"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.36.6/bin/windows/amd64/kubectl.exe", "2bc0fbea066016c62cfef307108c303c2f796420d4a5dfc844de6e25d4bc47e0"),
    },
    "1.36.5": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.36.5/bin/darwin/amd64/kubectl", "03338828c3ba74c37bf5964573fbfbab132eb5bb15da2f821c25a4043d6eb3f0"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.36.5/bin/darwin/arm64/kubectl", "c5850a4a6b9469b26cce47c1ab456285f58e308283dcdf72b4ddda3db49b0ec0"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.36.5/bin/linux/amd64/kubectl", "33bc88a24c3b09cf55bfd59e6ca977881b61fc3f25ab65bc80c65b430248648e"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.36.5/bin/linux/arm64/kubectl", "88fc1aca8fd0c1b44fe379f67c39bd6858bdfc50241dc55775f84d0f5b31da3a"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.36.5/bin/windows/amd64/kubectl.exe", "5e87156aa0b20e3c1c66db22a11d898f9a5f787513a3bbd8df2633c207a5a855"),
    },
    "1.36.4": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.36.4/bin/darwin/amd64/kubectl", "71a3aa7c2ee2c974d9fbb462cba0c5c04a4df2e8d85eee94714fd819ea3c4e63"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.36.4/bin/darwin/arm64/kubectl", "c9e4f713d6fee0043a3d835cca13077cda2bc0973840eb9779360df0b5bdfc69"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.36.4/bin/linux/amd64/kubectl", "8b8f088da2dab964f853b38464033b1be15ede2839eca751482357c45abdd05a"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.36.4/bin/linux/arm64/kubectl", "0ecf44450ee6063bf19dd166a103ee6df4a9034455c2abce626e6eea657d73fb"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.36.4/bin/windows/amd64/kubectl.exe", "31947857be7583f3e4e6d889a3fb781ca813a45c20f11ccb3ef309714d01a9f3"),
    },
    "1.36.3": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.36.3/bin/darwin/amd64/kubectl", "158b3b46cf74e8b6bd9b1d7cd30f665e3efb2bc1ec3c843ec925bcfdd2930de0"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.36.3/bin/darwin/arm64/kubectl", "fc8582acde13869a606730a79379d6515f30c68afcced0b5ac8789d5d002b7d6"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.36.3/bin/linux/amd64/kubectl", "ebbd080e7c2e275093b55915722043257eb24004363e20acb3c4d71919f88336"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.36.3/bin/linux/arm64/kubectl", "3d86f24401c41ae5a46ac50eef8865fe891d3647d324a0836f6c63757a126e62"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.36.3/bin/windows/amd64/kubectl.exe", "ba76657b79d0ebcc3c029c171fc83c96351ba5ce0e71d185f1e5b8b873360a5f"),
    },
    "1.36.2": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.36.2/bin/darwin/amd64/kubectl", "ce6c5e55cd17559e87e4fb5e73ebbbc2511bcf2b695d7a40c1b1461a9817d4b3"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.36.2/bin/darwin/arm64/kubectl", "4408c85c83fd3a31adaa555bdf3c7a6c81f74b19449a9060ba31ab91926f023d"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.36.2/bin/linux/amd64/kubectl", "1e9045ec32bea85da43de85f0065358529ea7c7a152eca78154fba5b58c27d82"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.36.2/bin/linux/arm64/kubectl", "c957eb8c4bea27a3bb35b269edd9082e27f027f7b76b20b5bf4afebc726c6d3e"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.36.2/bin/windows/amd64/kubectl.exe", "df04d82234b28ffbdcd36e79d596b85da6e9c736e1a7a55ff6910c648ff47af2"),
    },
    "1.36.1": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.36.1/bin/darwin/amd64/kubectl", "b4973e90ebb00537d735b63d6f8293c1959156e6ff435f6a43c08aeaa1a2e7d7"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.36.1/bin/darwin/arm64/kubectl", "9092778abaef3079449da4cd70ded0e4be112480c93efcdeace3155968d1d133"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.36.1/bin/linux/amd64/kubectl", "629d3f410e09bf49b64ae7079f7f0bda1191efed311f7d37fdbab0ad5b0ec2b7"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.36.1/bin/linux/arm64/kubectl", "59f7ee8e477fae658447607dc3c8790ac17a1b016c01c622c12070e969e2d4e7"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.36.1/bin/windows/amd64/kubectl.exe", "538f4229eee91a17b34724da7daade7687393d6988e33b723c6c306572c13900"),
    },
    "1.35.12": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.12/bin/darwin/amd64/kubectl", "b7df868e1fdc3decede81585420833708f79bc31b221c12eaafe30c8f80a9158"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.12/bin/darwin/arm64/kubectl", "c280c3ea64814f06deba5c8ff4bb8e275d5ea0e58a31bf4c0225fc2e59ef23d1"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.12/bin/linux/amd64/kubectl", "8f92535a14b567adbda5b48f8192105ad42f53027d9b5f9edb869451809917e6"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.12/bin/linux/arm64/kubectl", "5b00a68918f73c03b370264504ba5d378b39493d3267130b69f29cab0e019569"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.12/bin/windows/amd64/kubectl.exe", "df17980a56974926afe33c0389438ec1a189c2e47ae88c94804173ee05ec1e90"),
    },
    "1.35.11": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.11/bin/darwin/amd64/kubectl", "528798e1517180416df80b800ba520c3a33077d9fb7ce8999b75cebd4fc8fd01"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.11/bin/darwin/arm64/kubectl", "2eb5ac1342e3f5e18b95536e40691940995a9923e72c031b763ff3acbd7107b9"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.11/bin/linux/amd64/kubectl", "eeddea383a302f9a633a292af1d886054c7cf152fb407f827f12bfe286dc46d6"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.11/bin/linux/arm64/kubectl", "e69973a0b8c23412f2f6bba6a91b98579a1787c4d731fb4cb5987ba273763318"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.11/bin/windows/amd64/kubectl.exe", "5716da856ab16cf7d14a3b3b05582d531e8a324c3f4a21f844fdeb8bfd80b77f"),
    },
    "1.35.10": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.10/bin/darwin/amd64/kubectl", "4787e20d9029871845d8a57bf56f533870f5d98d9cf3b82b6f5e2ad5eaeee3a3"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.10/bin/darwin/arm64/kubectl", "77ec066f3404edb81760865c9cd812d03c25e9a89aa0349fd3c1aa60bd5fb068"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.10/bin/linux/amd64/kubectl", "c49a28f1f4efc4d475ed05f47f2ce8e563bf7bef69ed77fe1b924ea6d83b6327"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.10/bin/linux/arm64/kubectl", "283f1be6a46b3695b625e25030106b8ffe18bd0d3a900f5b65c259ca407f04f5"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.10/bin/windows/amd64/kubectl.exe", "c546d84d0b5b6c8a796ce328b9493f7a9260a67f775fe16425aa7b1ab10531b4"),
    },
    "1.35.9": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.9/bin/darwin/amd64/kubectl", "51a130a5ea965314a41d27e840e96a7f4e4c13c508ab5fa0fd101ee4c1829990"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.9/bin/darwin/arm64/kubectl", "652548e6a9405266c5acd2719703bc8d36befa46e79e151a0d646904aa32c89b"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.9/bin/linux/amd64/kubectl", "3cfeaf80be482b435b0aa214aff6e0b2c312ee23c0ff20810c75517b6004c6eb"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.9/bin/linux/arm64/kubectl", "39c98bca82875d9a9ddfb6f3c5ab17c3f78ea0801230683e538a67d5c053308d"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.9/bin/windows/amd64/kubectl.exe", "160bebf50d49ac4b5892370803da09cc26bbeabed6a4cf22bf382bd72d14d4d7"),
    },
    "1.35.8": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.8/bin/darwin/amd64/kubectl", "35c964c16432ea65eda6600d6ff4fea040d5eafcb6ad410297ba67d49b618148"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.8/bin/darwin/arm64/kubectl", "b8be50ae0c6665b646fb009f904a52cad30806deee19ab3b4fe5af2d68bd82eb"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.8/bin/linux/amd64/kubectl", "874d5e72dbb819f43cff16bcd1e4f8bac5b7f2361fe1e55049b0a6c676fb0cbf"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.8/bin/linux/arm64/kubectl", "cc749967b62f4422260bc9c0aa7a7c55f45175ae38cb8d95767b5d2b7e04c1fd"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.8/bin/windows/amd64/kubectl.exe", "f675d70224b42b84e0442e8d7644efbe440e4451a4b02bdc5d95823a96316ba8"),
    },
    "1.35.7": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.7/bin/darwin/amd64/kubectl", "d8759c6e98aeef7530eb5377eccb71a9343f924cd6be9a56aebd1a61055d7feb"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.7/bin/darwin/arm64/kubectl", "b5de801897bf7b69a5de2287c509b81c658d8de1bf9960c9a39f554b720c416f"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.7/bin/linux/amd64/kubectl", "12e97f9d23a9f6cbb87b89becd6bd291e1a858a3379a4e11e2c822c4c1530052"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.7/bin/linux/arm64/kubectl", "5103d45b8881434d417694057b8ccb5ae79fd310a5c5c13e403c5e62e15909be"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.7/bin/windows/amd64/kubectl.exe", "adece83a34b8c09b2fd8d8329905e13ec88f303974f1a9436f44226591fca238"),
    },
    "1.35.6": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.6/bin/darwin/amd64/kubectl", "fa6b472ca1e542e171d7daedd9435b8e9650bc18d42a57eb930a51f48ca58874"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.6/bin/darwin/arm64/kubectl", "1827b555615791c1c1065dd64870eb49a4e00e9dfd389a82a2ef1d31bb46d200"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.6/bin/linux/amd64/kubectl", "5d11e2ba01ea68ffd053f56e27738e2b4330013ee67f7e46c6da6c585d3c9926"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.6/bin/linux/arm64/kubectl", "c0f97f31c9ddc22d4951d543a1a7125a9af4b31e895ad4aa99899c4ba2a6ff0b"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.6/bin/windows/amd64/kubectl.exe", "ce1c21d0e0a64fa249fad3b6372c14479e7901fedf6d5a425d92c46c2bd87442"),
    },
    "1.35.5": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.5/bin/darwin/amd64/kubectl", "d6af0a35e78865ab3352a3f76e7346041f6657d08641db1c1e93830210fce334"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.5/bin/darwin/arm64/kubectl", "4d79aa4ca3015d6c70ac593d8c387efe09f4000b5ff1098f42610e6030a8ccb3"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.5/bin/linux/amd64/kubectl", "90f75ea6ecc9ea5633262e1c0b83a40560003b30fc94a04cb099404fcef0c224"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.5/bin/linux/arm64/kubectl", "ac69e06fd6860d69786692f5af1c3a1208ed54f8366a4d97ab15c172e99765ee"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.5/bin/windows/amd64/kubectl.exe", "5d8b15772199f652286ca8a17ba683cb453dcbbba40dc948f71fec81d9e9ca30"),
    },
    "1.35.4": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.4/bin/darwin/amd64/kubectl", "dddb01bddb96f78e48e33105ccfa2feedff585a8b2e3b812f5d0f64c7403710a"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.4/bin/darwin/arm64/kubectl", "ec644a2473b64b486987f695dfb1867963ce6d42d267b86e944585a546f92b5d"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.4/bin/linux/amd64/kubectl", "b529430df69a688fd61b64ad2299edb5fd71cb58be2a4779dba624c7d3510efd"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.4/bin/linux/arm64/kubectl", "6a5a4cc4e396d7626a7a693a3044b51c75520f81db30fe6816c2554e53be336f"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.4/bin/windows/amd64/kubectl.exe", "d77d03309bd80de56dafe8ca59ff6f2076e2ed4ee61c6a94657a4b6e945210e6"),
    },
    "1.35.3": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.3/bin/darwin/amd64/kubectl", "2f339b1eae2e1792ec08da281b37afbeee94f70bed6b7398e7efd81ba08f8d37"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.3/bin/darwin/arm64/kubectl", "280651239d84bab214ba83403666bf6976a5fa0dbdb41404f26eb6f276d34963"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.3/bin/linux/amd64/kubectl", "fd31c7d7129260e608f6faf92d5984c3267ad0b5ead3bced2fe125686e286ad6"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.3/bin/linux/arm64/kubectl", "6f0cd088a82dde5d5807122056069e2fac4ed447cc518efc055547ae46525f14"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.3/bin/windows/amd64/kubectl.exe", "6c367f9c34be9a13a94eb523dd62006973e1d051adea7d6bcf800dde3f6e84df"),
    },
    "1.35.2": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.2/bin/darwin/amd64/kubectl", "163955964d4ed9e66656eab45c0114f5c1110d1b430ace432b20ddc430023df5"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.2/bin/darwin/arm64/kubectl", "b0b59cdd7ba20ca20b85214943100e578dd50ddd85242fcddf277a87c2249706"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.2/bin/linux/amd64/kubectl", "924eb50779153f20cb668117d141440b95df2f325a64452d78dff9469145e277"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.2/bin/linux/arm64/kubectl", "cd859449f54ad2cb05b491c490c13bb836cdd0886ae013c0aed3dd67ff747467"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.2/bin/windows/amd64/kubectl.exe", "a6d02010aae330a3031afe7843747d5a18db59c9f0bca415e45fb24bbdccdd2c"),
    },
    "1.35.1": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.35.1/bin/darwin/amd64/kubectl", "07a04d82bc2de2f5d53dfd81f2109ca864f634a82b225257daa2f9c2db15ccef"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.35.1/bin/darwin/arm64/kubectl", "2b000dded317319b1ebca19c2bc70f772c7aaa0e8962fae2d987ba04dd1a1b50"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.35.1/bin/linux/amd64/kubectl", "36e2f4ac66259232341dd7866952d64a958846470f6a9a6a813b9117bd965207"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.35.1/bin/linux/arm64/kubectl", "706256e21a4e9192ee62d1a007ac0bfcff2b0b26e92cc7baad487a6a5d08ff82"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.35.1/bin/windows/amd64/kubectl.exe", "d2d28ca3440ed94262b9b4bffb30119cfca69ac30b9cad531a08e8ebd9720dd2"),
    },
    "1.34.12": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.12/bin/darwin/amd64/kubectl", "cefed789392b4d1f75cb81ee803d89c2bad68ec35414df127779a5557da00516"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.12/bin/darwin/arm64/kubectl", "0c37a655d8495312c90554b61b9ff8400077e743ae2dc07008a529667a750db9"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.12/bin/linux/amd64/kubectl", "90b7b9058ffeb5c10710bb1c73f541eaf426fb1b4e87df435db669de9a2564a2"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.12/bin/linux/arm64/kubectl", "c819e3eb6a540d4f1e6aacaac85580bf0793bd1e7d05095a47407733ccf0cfb7"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.12/bin/windows/amd64/kubectl.exe", "df1eabf29654d57e250fed6e7573b94a8c0f5ae83179a71b540a5bf8ad112276"),
    },
    "1.34.11": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.11/bin/darwin/amd64/kubectl", "49e6f1dbfef237b64dd2887a22b03bed16c6aab8883d4c7300eea4d76bfcd095"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.11/bin/darwin/arm64/kubectl", "d9e0946a4446cfd66495676273aa71c64566a49e63580136eb138ef6b562c4d9"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.11/bin/linux/amd64/kubectl", "8efbb9435132a190920eb65a47a8c1ecf755ad85ab57a600c9bedbab460bb7a8"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.11/bin/linux/arm64/kubectl", "5b045a4712674c88a56fd98eef4285689738b7fbe8735e1b9ee3509521af5cb4"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.11/bin/windows/amd64/kubectl.exe", "8e352ca98d4cbba570731b0254705f88ef11dc0fd831d845e8b5bd21003bd778"),
    },
    "1.34.10": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.10/bin/darwin/amd64/kubectl", "10d81e40dfdb3869f94535eace2f1d9098406bdf8c611447bedadb3fbc3bb350"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.10/bin/darwin/arm64/kubectl", "25f48d8fa23c39d844f9e384350056af496151a35d25b8e9e9c1e97f2f378be7"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.10/bin/linux/amd64/kubectl", "95bd70842bd11a524d24acd5b68726899e3488e153e45e2b4ae846545beda050"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.10/bin/linux/arm64/kubectl", "52d3aeefea32fdfa3671ccd636be5da463ddfd0a2fc09d7bcbaedcff4c76cad5"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.10/bin/windows/amd64/kubectl.exe", "d65219a899e8eaa243467a40cb9c079a68e19b2647bf02bedbbc9f37048bf976"),
    },
    "1.34.9": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.9/bin/darwin/amd64/kubectl", "0dc573119159e7ca4f77b3853903c27750f339d23776040493ec6fbece110aa0"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.9/bin/darwin/arm64/kubectl", "fb4448843b83ba82ccfd1d634764ef29a9b47d830a896e87bde496f876a980ac"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.9/bin/linux/amd64/kubectl", "73bb6f5063caadae1e73a39de018d8ad21755984bea35358484db817859e7634"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.9/bin/linux/arm64/kubectl", "63317b16a5264af47169b54dafd1878fed29031ebc8367960dd3b88484334e04"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.9/bin/windows/amd64/kubectl.exe", "55ebcb030556f8c3f1e80814fdc0a6a2679d59db179c95966023d8b524f4a62e"),
    },
    "1.34.8": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.8/bin/darwin/amd64/kubectl", "149be66a64b26c59a7bf5037a895b8ecb244d8224d84f533584457355a44520b"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.8/bin/darwin/arm64/kubectl", "173e101c8f9f195ea16771a1262313ea4c916d4d517f72902b0afd57f61c1917"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.8/bin/linux/amd64/kubectl", "f6249132865c13abe3c9dd5038f5da65849cb86eee1608c001831504e481aa8c"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.8/bin/linux/arm64/kubectl", "4c9fe1f717738950c638c38056130a8db5075e6413ae36d8687221a240cdf88b"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.8/bin/windows/amd64/kubectl.exe", "35bc3cb7050f6d39436e6c486c65e2d2d6198988b10c5e76b58b8c929373a7fa"),
    },
    "1.34.7": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.7/bin/darwin/amd64/kubectl", "8f2109d4e9b33f073b9849bee0c43cd7e6dd3af91657cbcffd33b8d37b1d8e76"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.7/bin/darwin/arm64/kubectl", "f808be27a5cfc1d2cb7c94ad47b7edcdf2d1489099653862e78aced77efb57ff"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.7/bin/linux/amd64/kubectl", "b46ecf2b80f76d5a7d58c296c2e11e42c85eaa1eb866ddbc1e91625f71c21000"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.7/bin/linux/arm64/kubectl", "93d2113f1f38b5709f2955b7981fcd37d675c9aafda81702c202a63361b6093b"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.7/bin/windows/amd64/kubectl.exe", "cd158f0f6e4e7624a7d82706d13b9fa8c70aa3026658217a2cf260d0933c4aa9"),
    },
    "1.34.6": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.6/bin/darwin/amd64/kubectl", "3bde7b469f34195c0654a251453106409dd1ff970a0e2bcd143155f6685f4c5a"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.6/bin/darwin/arm64/kubectl", "5629f4f9c82c58092c617d18deca543f7dec388aed28d22aade18e183c794e0f"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.6/bin/linux/amd64/kubectl", "3166155b17198c0af34ff5a360bd4d9d58db98bafadc6f3c2a57ae560563cd6b"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.6/bin/linux/arm64/kubectl", "a49a439f83f504e6bc051f516a8baf8d2220d74110f7f9bcaf25feac69e368d1"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.6/bin/windows/amd64/kubectl.exe", "0a1f4ec0c89160e0e433c6a0e37dbf8503ba5a11632b3fb198d2860603a2fbc9"),
    },
    "1.34.5": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.5/bin/darwin/amd64/kubectl", "61ccfd05992fcc1135818d25691e55997155e914c98b704df7ddd542339a93cb"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.5/bin/darwin/arm64/kubectl", "0c0b575db594e0f8842aa44e5d36b224bb9f8bf4b92cd34c0547d29b61a0277f"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.5/bin/linux/amd64/kubectl", "6a17dd8387783b3144a65535e38d02c351027e9718ea34a6c360476cb26d28bb"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.5/bin/linux/arm64/kubectl", "2d433b53b99ea532f877df6fa5044286e3950d4933967ac3d99262760bc649fd"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.5/bin/windows/amd64/kubectl.exe", "ecaabd85663e2beece62c53bcf4ad999e1959f60abd69188837e1a22d98604eb"),
    },
    "1.34.4": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.4/bin/darwin/amd64/kubectl", "9861e775578651d903a779f840ff8e4c0013ae29a1ffc67f05d967262fcf734c"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.4/bin/darwin/arm64/kubectl", "d9b239414a5fdf624835bfb62eef28a0885f1645d579f98056a9ab3293f51f87"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.4/bin/linux/amd64/kubectl", "d50c359d95e0841eaad08ddc27c7be37cba8fdccfba5c8e2ded65e121ff112db"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.4/bin/linux/arm64/kubectl", "5b982c0644ab1e27780246b9085a5886651b4a7ed86243acbb2bacc1bea01dda"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.4/bin/windows/amd64/kubectl.exe", "cbb29e9943d6afcc23a39ec62970495230637ebe6c26df063dcd62b19bea7f85"),
    },
    "1.34.3": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.3/bin/darwin/amd64/kubectl", "657afbd0e653c4ce3af1b5a645a4eaba282cf8eb2bcda7191ff60866e50e4d7f"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.3/bin/darwin/arm64/kubectl", "e51367d2107d605f4edd7c2fb25897b0c0695a7de1a9f9d04cd6c9356b890b14"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.3/bin/linux/amd64/kubectl", "ab60ca5f0fd60c1eb81b52909e67060e3ba0bd27e55a8ac147cbc2172ff14212"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.3/bin/linux/arm64/kubectl", "46913a7aa0327f6cc2e1cc2775d53c4a2af5e52f7fd8dacbfbfd098e757f19e9"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.3/bin/windows/amd64/kubectl.exe", "5ef6e0b019cfea5b0eff55b576c0118f64c0758a8bcbf52587c7f454f302f7bc"),
    },
    "1.34.2": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.2/bin/darwin/amd64/kubectl", "d2a71bb7dd7238287f2ba4efefbad4f98584170063f7d9e6c842f772d9255d45"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.2/bin/darwin/arm64/kubectl", "8f38d3a38ae317b00ebf90254dc274dd28d8c6eea4a4b30c5cb12d3d27017b6d"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.2/bin/linux/amd64/kubectl", "9591f3d75e1581f3f7392e6ad119aab2f28ae7d6c6e083dc5d22469667f27253"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.2/bin/linux/arm64/kubectl", "95df604e914941f3172a93fa8feeb1a1a50f4011dfbe0c01e01b660afc8f9b85"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.2/bin/windows/amd64/kubectl.exe", "7d34dcc49a185d64194ff3e952d5621b7da4f5562fa83df5acf305bd1f7de9cc"),
    },
    "1.34.1": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.1/bin/darwin/amd64/kubectl", "bb211f2b31f2b3bc60562b44cc1e3b712a16a98e9072968ba255beb04cefcfdf"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.1/bin/darwin/arm64/kubectl", "d80e5fa36f2b14005e5bb35d3a72818acb1aea9a081af05340a000e5fbdb2f76"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.1/bin/linux/amd64/kubectl", "7721f265e18709862655affba5343e85e1980639395d5754473dafaadcaa69e3"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.1/bin/linux/arm64/kubectl", "420e6110e3ba7ee5a3927b5af868d18df17aae36b720529ffa4e9e945aa95450"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.1/bin/windows/amd64/kubectl.exe", "d118a8ddb0de15ff230189c85f5157e752405eb0ae8fa680d284de094c9a20f0"),
    },
    "1.34.0": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.34.0/bin/darwin/amd64/kubectl", "a5904061dd5c8e57d55e52c78fa23790e76de30924b26ba31be891e75710d7a9"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.34.0/bin/darwin/arm64/kubectl", "d491f4c47c34856188d38e87a27866bd94a66a57b8db3093a82ae43baf3bb20d"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.34.0/bin/linux/amd64/kubectl", "cfda68cba5848bc3b6c6135ae2f20ba2c78de20059f68789c090166d6abc3e2c"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.34.0/bin/linux/arm64/kubectl", "00b182d103a8a73da7a4d11e7526d0543dcf352f06cc63a1fde25ce9243f49a0"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.34.0/bin/windows/amd64/kubectl.exe", "856b6a92556452e249db940e7fdb8d8f8f622805d25f67de09a4d4d2da6f6132"),
    },
    "1.33.12": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.12/bin/darwin/amd64/kubectl", "1d6d17863d6419455abd952752ad8d7217ab8aed4fb6a1d00329d975fb3359d3"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.12/bin/darwin/arm64/kubectl", "5e6348cee1f3c1a889db7d547cb22d3921b608665a72f0de6aec27c6080bc380"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.12/bin/linux/amd64/kubectl", "fe80ae4133b44fa2077db4af144e80765eb1b3b2eede55fbff6933c4374d8c6e"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.12/bin/linux/arm64/kubectl", "d1a1f7b86859108406e997430a59c95c72a77cc33cdc4faccd046407aff2cfac"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.12/bin/windows/amd64/kubectl.exe", "e7a5680bbb8fc318e9514ff1571266227f39c1e42b2e9c399acac7a1f846d1a7"),
    },
    "1.33.11": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.11/bin/darwin/amd64/kubectl", "331ac749697d5f4f0fb4d3340f8ff372a423b04b47b0ade9703fd6b057542727"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.11/bin/darwin/arm64/kubectl", "c5cd1a3755b91ef49a7b21b9ab2782d8ca83b4aed6b39b5e13ddb19983c3924a"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.11/bin/linux/amd64/kubectl", "5d0ff87b99e4bbc38b9876b3172c414f8691008d291e36f89547318925ce7716"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.11/bin/linux/arm64/kubectl", "75ba96c8cc1f74c67ef3890e43186c0f308ee71d71c8d517879fd703c922d903"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.11/bin/windows/amd64/kubectl.exe", "310d6ff79bd679b9ecb06124ff2448d66668adedf352c462c11bc39a83c9128a"),
    },
    "1.33.10": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.10/bin/darwin/amd64/kubectl", "11bfd6b9951ad7c8ac2f1745fe38d28fdd34f10878031ae2c555d4a4e705383c"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.10/bin/darwin/arm64/kubectl", "267f192029c0362b70fe0d99bc24cd8d5484fba1934ae7df2aa1728885739a35"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.10/bin/linux/amd64/kubectl", "f156acb753ee4366789ab7a663916eb580e7ee1b9e449bc9b052181db524e3f5"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.10/bin/linux/arm64/kubectl", "e9494229893ccddc81065275c0e5f21167518ab939f0e95aecb649fb4b41c112"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.10/bin/windows/amd64/kubectl.exe", "5e5fc16e114e77500d5e74ce3eb9901fe53da8720ad1d6cadec6609721cbff62"),
    },
    "1.33.9": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.9/bin/darwin/amd64/kubectl", "26b2eafcfafaf9fae8d3a5e280571ebdbf46d5f90dffe43e71fd6c721a1fd372"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.9/bin/darwin/arm64/kubectl", "9699c9369a2ed65e73e9721b14d88ac14be27858c558dfb6e813503b93cd7056"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.9/bin/linux/amd64/kubectl", "9e33e3234c0842cd44a12c13e334b4ce930145ea84b855ce7cc0a7b6bc670c22"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.9/bin/linux/arm64/kubectl", "af4dc943a6f447ecb070340efe63c7f8ee2808e6c0bc42126efe7cde0cc1e69b"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.9/bin/windows/amd64/kubectl.exe", "e0af0b84fb9323c1e9f705bcd7071476fcd117d1f252270059e194920c57bf71"),
    },
    "1.33.8": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.8/bin/darwin/amd64/kubectl", "713ceda90ca7d0de8ce70f74f6613064a74a47a7a8b2cffe3785f9b3f4a61ecc"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.8/bin/darwin/arm64/kubectl", "a43be01c74267e2748ddfdeaa33eeda6dbe073b6f369df6b3ffcfdc6843f7ad9"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.8/bin/linux/amd64/kubectl", "7f9c3faab7c9f9cc3f318d49eb88efc60eb3b3a7ce9eee5feb39b1280e108a29"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.8/bin/linux/arm64/kubectl", "76e284669f1f6343bd9fe2a011757809c8c01cf51da9f85ee6ef4eb93c8393a8"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.8/bin/windows/amd64/kubectl.exe", "3d1d28a143623941972142e43ab827b6161c489bac9d3d38f209eda43bd5da4d"),
    },
    "1.33.7": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.7/bin/darwin/amd64/kubectl", "45be3f5293da84d97e86580a541b247fe3cec60196fdd6abd2b811d7dd4d3f1b"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.7/bin/darwin/arm64/kubectl", "2e333f56d115081af83a48b5f31a91fb32852550f8117a0a31cf8bae2e601704"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.7/bin/linux/amd64/kubectl", "471d94e208a89be62eb776700fc8206cbef11116a8de2dc06fc0086b0015375b"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.7/bin/linux/arm64/kubectl", "fa7ee98fdb6fba92ae05b5e0cde0abd5972b2d9a4a084f7052a1fd0dce6bc1de"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.7/bin/windows/amd64/kubectl.exe", "df8bead144a7a997a79c480083061955ddcd171f803631ac1239c0bd6a8f36ac"),
    },
    "1.33.6": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.6/bin/darwin/amd64/kubectl", "a0f485c2b8296c84fda606dd585e2458a06a41235f1e96348cf64a2f527f6e77"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.6/bin/darwin/arm64/kubectl", "ba6e00a0479d45a4aa59ad550ed0fd68696e73bd2d43d0e00213fba41f61fa54"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.6/bin/linux/amd64/kubectl", "d25d9b63335c038333bed785e9c6c4b0e41d791a09cac5f3e8df9862c684afbe"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.6/bin/linux/arm64/kubectl", "3ab32d945a67a6000ba332bf16382fc3646271da6b7d751608b320819e5b8f38"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.6/bin/windows/amd64/kubectl.exe", "bc2e96179cce21fa3ef6e216fe853f41d08850f73f61a150d1485ee18a16acea"),
    },
    "1.33.5": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.5/bin/darwin/amd64/kubectl", "ebdefb65c60c920510a605f13622e7eadb85bb83ba393d9eed2389bac30672b1"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.5/bin/darwin/arm64/kubectl", "22f7256932c1c5205d7323a63d16253b8405ecccfd57c7a2484d3219c6822d3e"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.5/bin/linux/amd64/kubectl", "6a12d6c39e4a611a3687ee24d8c733961bb4bae1ae975f5204400c0a6930c6fc"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.5/bin/linux/arm64/kubectl", "6db7c5d846c3b3ddfd39f3137a93fe96af3938860eefdbf2429805ee1656e381"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.5/bin/windows/amd64/kubectl.exe", "2fa5d21aa99afe994b1e929054d4ca701f7dd5e8124f8f1c83d28186474bc00b"),
    },
    "1.33.4": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.4/bin/darwin/amd64/kubectl", "4b39b8bb12e78ce801b39c9ec50421e3d6e144d8e3f113cd18e6d61709b8c73b"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.4/bin/darwin/arm64/kubectl", "a44662db083fdd1b19ce55ba77eb64d51206310bbae90df90eb5d9e30ea54603"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.4/bin/linux/amd64/kubectl", "c2ba72c115d524b72aaee9aab8df8b876e1596889d2f3f27d68405262ce86ca1"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.4/bin/linux/arm64/kubectl", "76cd7a2aa59571519b68c3943521404cbce55dafb7d8866f8d0ea2995b396eef"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.4/bin/windows/amd64/kubectl.exe", "15487c2a017af8ef8a5fbc2390af78b90f98d2909f23eeb684c64a8af3f7c4eb"),
    },
    "1.33.3": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.3/bin/darwin/amd64/kubectl", "9652b55a58e84454196a7b9009f6d990d3961e2bd4bd03f64111d959282b46b1"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.3/bin/darwin/arm64/kubectl", "3de173356753bacb215e6dc7333f896b7f6ab70479362146c6acca6e608b3f53"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.3/bin/linux/amd64/kubectl", "2fcf65c64f352742dc253a25a7c95617c2aba79843d1b74e585c69fe4884afb0"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.3/bin/linux/arm64/kubectl", "3d514dbae5dc8c09f773df0ef0f5d449dfad05b3aca5c96b13565f886df345fd"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.3/bin/windows/amd64/kubectl.exe", "fbcb21ae1f8e0313ca44c9a3392f62523caf8c1a23b49c80e01cbf541060d592"),
    },
    "1.33.2": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.2/bin/darwin/amd64/kubectl", "ff468749bd3b5f4f15ad36f2a437e65fcd3195a2081925140334429eaced1a8a"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.2/bin/darwin/arm64/kubectl", "8730bf6dab538a1e9710a3668e2cd5f1bdc3c25c68b65a57c5418bdc3472769c"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.2/bin/linux/amd64/kubectl", "33d0cdec6967817468f0a4a90f537dfef394dcf815d91966ca651cc118393eea"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.2/bin/linux/arm64/kubectl", "54dc02c8365596eaa2b576fae4e3ac521db9130e26912385e1e431d156f8344d"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.2/bin/windows/amd64/kubectl.exe", "c45a0fb477262eebd4a4a2936ea6bd10ce6a7db8f1356cff6e703c948538c76b"),
    },
    "1.33.1": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.33.1/bin/darwin/amd64/kubectl", "8d36a5c66142547ad16e332942fd16a0ca2b3346d9ebaab6c348de2c70d9d875"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.33.1/bin/darwin/arm64/kubectl", "8ae6823839993bb2e394c3cf1919748e530642c625dc9100159595301f53bdeb"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.33.1/bin/linux/amd64/kubectl", "5de4e9f2266738fd112b721265a0c1cd7f4e5208b670f811861f699474a100a3"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.33.1/bin/linux/arm64/kubectl", "d595d1a26b7444e0beb122e25750ee4524e74414bbde070b672b423139295ce6"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.33.1/bin/windows/amd64/kubectl.exe", "815c3c39984d1f7347486ad58b8e33e61ee87bc8ad79e0dbc9793e22200614fb"),
    },
    "1.32.13": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.13/bin/darwin/amd64/kubectl", "925e89bdf7e30d9a356625b3b368b93261300cdee6c053935eb50ed9e657e769"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.13/bin/darwin/arm64/kubectl", "97c78912825a83e91c67fdae588a5a26dec53d58370210c78612dec04a71fc21"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.13/bin/linux/amd64/kubectl", "db2ae479a63f3665d7f704ab18c0d4d4050144237980763221835b7305703c4c"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.13/bin/linux/arm64/kubectl", "b1f87f196633a89208546d79bfa4e2470bda70e7bf42c4d3adb008ec208da9d1"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.13/bin/windows/amd64/kubectl.exe", "3dbef017631b5052a2f2f17246295afd137925687f5bf9c4cb7ca90ff45e4b37"),
    },
    "1.32.12": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.12/bin/darwin/amd64/kubectl", "784afed9df776945578dc3be1fc1fa4154badbee5699c2954bd0643315ce00aa"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.12/bin/darwin/arm64/kubectl", "2e59daf8dc865e68ce61a0e00a97ac0fb900fc250c6c25355f7592c3d6cf8ab7"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.12/bin/linux/amd64/kubectl", "adac5674d19f47ed3f0620bfeb1932d3d5f4557d49f311f6f65b6b75e0721ee1"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.12/bin/linux/arm64/kubectl", "86fa465134c54de6202d89d41eb89504810236cc968e1402a31f3674f66ffdbd"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.12/bin/windows/amd64/kubectl.exe", "f69dfdcbbb3a51a3cc76715314cebec782bcc8f52b516f8e024041a299ec3b93"),
    },
    "1.32.11": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.11/bin/darwin/amd64/kubectl", "8d0b610df71632d0e9b9c1aa16dde5ec666c05bf24e401ecf20fd27af16879ad"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.11/bin/darwin/arm64/kubectl", "a39978a062f0df17d4a5551bd2e3a91eda90039196653935c50140be547141d3"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.11/bin/linux/amd64/kubectl", "48581d0e808bd8b7d3c3fc014e86b170e25a987df04c8a879b982b28a5180815"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.11/bin/linux/arm64/kubectl", "b1c91c106ec20e61c5dff869e9a39e6af4fb96572bddaac9cce307dfa3ed2348"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.11/bin/windows/amd64/kubectl.exe", "8c350738ff800c42e4a11b026f73a656e09213a230a91b9a5646ea3a177edff3"),
    },
    "1.32.10": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.10/bin/darwin/amd64/kubectl", "626b52743531779981e7800aaac53a9cf4fc9c0266311c33faaa3854617f6129"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.10/bin/darwin/arm64/kubectl", "e6f7871732d5d80eb3987be13b986c9f8210f0f11f9b8b731330ba6c089056e0"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.10/bin/linux/amd64/kubectl", "6e14ef4e509e9f3d1dfc2815643f832f853d2d9f6622d4a0f83f77c7e4014b57"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.10/bin/linux/arm64/kubectl", "1f4229526e16bf9f5b854fbf3bdb9c7040404a29c1d1e4193258b8a73de06e92"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.10/bin/windows/amd64/kubectl.exe", "b7a550dad8945c7c5fa2c86951cb517c90bf9a64f44cc153cfd1b7139dcd1a8e"),
    },
    "1.32.9": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.9/bin/darwin/amd64/kubectl", "fb7e76a98ee3923615e0e98e42105c7b77ca80c2310b977f56784515190c1941"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.9/bin/darwin/arm64/kubectl", "8735038bb808e3c0acd5c553573f4ef2ac6a9ff508e077d46aa5b86b163bf7d2"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.9/bin/linux/amd64/kubectl", "509ae171bac7ad3b98cc49f5594d6bc84900cf6860f155968d1059fde3be5286"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.9/bin/linux/arm64/kubectl", "d5f6b45ad81b7d199187a28589e65f83406e0610b036491a9abaa49bfd04a708"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.9/bin/windows/amd64/kubectl.exe", "730b26050e1395b5ba4dfc4cb6e84b8d79d01e2ca3e95328fb14ef296c30ab58"),
    },
    "1.32.8": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.8/bin/darwin/amd64/kubectl", "a00a8fadd4a7ca520e68e88a640ca60b4601695f68b8dcde33293ed709c8c807"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.8/bin/darwin/arm64/kubectl", "01e5c58a305f309bd4f268125ba8a9c138a20ca9d602c74cd6b37a0d45fc5818"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.8/bin/linux/amd64/kubectl", "0fc709a8262be523293a18965771fedfba7466eda7ab4337feaa5c028aa46b1b"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.8/bin/linux/arm64/kubectl", "8a7371e54187249389a9aa222b150d61a4a745c121ab24dbcbb56d1ac2d0b912"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.8/bin/windows/amd64/kubectl.exe", "aa291c1e09267e193bb58cd6533b1824ca11ed0e56ca0869f614c6181d8a4bf2"),
    },
    "1.32.7": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.7/bin/darwin/amd64/kubectl", "050a5b4227a07c6d7f5add1863323f9db90b97c12874e2218224c9be74286980"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.7/bin/darwin/arm64/kubectl", "07a3511f02763076859e37abae33e1513285feec0482798a547441128f84662b"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.7/bin/linux/amd64/kubectl", "b8f24d467a8963354b028796a85904824d636132bef00988394cadacffe959c9"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.7/bin/linux/arm64/kubectl", "232f6e517633fbb4696c9eb7a0431ee14b3fccbb47360b4843d451e0d8c9a3a2"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.7/bin/windows/amd64/kubectl.exe", "06468f371634191e8a3d7ec63c463dbf81a27518a9f87309153e67d760f94eff"),
    },
    "1.32.6": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.6/bin/darwin/amd64/kubectl", "ad0c1880b1bcd36869d75a54c3401b718c091d75d11d08f57034fb7b4712f6ef"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.6/bin/darwin/arm64/kubectl", "8ac847473a6794dd35d2b980c9249b79dedb6e234d00fd0f223cf6b67be12999"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.6/bin/linux/amd64/kubectl", "0e31ebf882578b50e50fe6c43e3a0e3db61f6a41c9cded46485bc74d03d576eb"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.6/bin/linux/arm64/kubectl", "f7bac84f8c35f55fb2c6ad167beb59eba93de5924b50bbaa482caa14ff480eec"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.6/bin/windows/amd64/kubectl.exe", "3b4aabd90c52e01557f08cb2747431a78767cf978646812a69d8d53d73f7049e"),
    },
    "1.32.5": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.5/bin/darwin/amd64/kubectl", "f357d30fc338eb914e6e7a5e0408852d3011fac18d98f4484c4861c4c2cead3c"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.5/bin/darwin/arm64/kubectl", "b3b08783545e735b030376627133ddf53dc0e2c2ed4c413d87d4bcd7c2b0c632"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.5/bin/linux/amd64/kubectl", "aaa7e6ff3bd28c262f2d95c8c967597e097b092e9b79bcb37de699e7488e3e7b"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.5/bin/linux/arm64/kubectl", "9edee84103e63c40a37cd15bd11e04e7835f65cb3ff5a50972058ffc343b4d96"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.5/bin/windows/amd64/kubectl.exe", "df01c85015fa2b19fa7f92a7704aae9de5b5dc70fed32a01bd26f57f7ba563a5"),
    },
    "1.32.4": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.4/bin/darwin/amd64/kubectl", "061f65fe5405538f6fe8edd3c3373f479a1d59944ebf6268905535a617151d16"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.4/bin/darwin/arm64/kubectl", "01344900ac3c2c97a3290e9465d36f0dea20ca4533d226dfbe7c9a90e80ff9d4"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.4/bin/linux/amd64/kubectl", "10d739e9af8a59c9e7a730a2445916e04bc9cbb44bc79d22ce460cd329fa076c"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.4/bin/linux/arm64/kubectl", "c6f96d0468d6976224f5f0d81b65e1a63b47195022646be83e49d38389d572c2"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.4/bin/windows/amd64/kubectl.exe", "8e93d01f8efe80db614cf7dc422f9bb3fbad1b16f82d13f0ea70441441e486e4"),
    },
    "1.32.3": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.3/bin/darwin/amd64/kubectl", "b814c523071cd09e27c88d8c87c0e9b054ca0cf5c2b93baf3127750a4f194d5b"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.3/bin/darwin/arm64/kubectl", "a110af64fc31e2360dd0f18e4110430e6eedda1a64f96e9d89059740a7685bbd"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.3/bin/linux/amd64/kubectl", "ab209d0c5134b61486a0486585604a616a5bb2fc07df46d304b3c95817b2d79f"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.3/bin/linux/arm64/kubectl", "6c2c91e760efbf3fa111a5f0b99ba8975fb1c58bb3974eca88b6134bcf3717e2"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.3/bin/windows/amd64/kubectl.exe", "3fd1576a902ecf713f7d6390ae01799e370883e0341177ee09dbdc362db953e3"),
    },
    "1.32.2": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.2/bin/darwin/amd64/kubectl", "371b8fbd481e1e9052ace16d9c243e92618a2ea9a18c1aaf235d35fef20c0c32"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.2/bin/darwin/arm64/kubectl", "31b6318deaa72014b72121e1c7a2e12496d077cee49bbeda94250aec4c978ffb"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.2/bin/linux/amd64/kubectl", "4f6a959dcc5b702135f8354cc7109b542a2933c46b808b248a214c1f69f817ea"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.2/bin/linux/arm64/kubectl", "7381bea99c83c264100f324c2ca6e7e13738a73b8928477ac805991440a065cd"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.2/bin/windows/amd64/kubectl.exe", "cf51a1c6bf3b6ba6a5b549d1debf8aa6afb00c4c5a3d5d4bb1072f54cbe4390f"),
    },
    "1.32.1": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.1/bin/darwin/amd64/kubectl", "8bffe90f5a034d392a0ba6fd7ee16c0d40b1dba1ccc4350821102c5d5c56d846"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.1/bin/darwin/arm64/kubectl", "5b89f9598e2e7da04cc0b5dd6e8daca01d23855fd00c8ea259fd2aab993114db"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.1/bin/linux/amd64/kubectl", "e16c80f1a9f94db31063477eb9e61a2e24c1a4eee09ba776b029048f5369db0c"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.1/bin/linux/arm64/kubectl", "98206fd83a4fd17f013f8c61c33d0ae8ec3a7c53ec59ef3d6a0a9400862dc5b2"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.1/bin/windows/amd64/kubectl.exe", "b6378f34dcab2d411fb7a89ba700df0f784c0b063dd02dbb92396a72c4d3104e"),
    },
    "1.32.0": {
        "darwin_amd64": ("https://dl.k8s.io/release/v1.32.0/bin/darwin/amd64/kubectl", "516585916f499077fac8c2fdd2a382818683f831020277472e6bcf8d1a6f9be4"),
        "darwin_arm64": ("https://dl.k8s.io/release/v1.32.0/bin/darwin/arm64/kubectl", "5bfd5de53a054b4ef614c60748e28bf47441c7ed4db47ec3c19a3e2fa0eb5555"),
        "linux_amd64": ("https://dl.k8s.io/release/v1.32.0/bin/linux/amd64/kubectl", "646d58f6d98ee670a71d9cdffbf6625aeea2849d567f214bc43a35f8ccb7bf70"),
        "linux_arm64": ("https://dl.k8s.io/release/v1.32.0/bin/linux/arm64/kubectl", "ba4004f98f3d3a7b7d2954ff0a424caa2c2b06b78c17b1dccf2acc76a311a896"),
        "windows_amd64": ("https://dl.k8s.io/release/v1.32.0/bin/windows/amd64/kubectl.exe", "3601cb47c4d6a42b033a8f8fca68bc6f24baa99f5a1250fdb138d24a6c7cc749"),
    },
}

DEFAULT_KUBECTL_VERSION = "1.38.0"
DEFAULT_KUBECTL_REPOSITORY = "kubectl"

KUBECTL_PLATFORMS = {
    "darwin_amd64": struct(
        release_platform = "macos-amd64",
        compatible_with = [
            "@platforms//os:macos",
            "@platforms//cpu:x86_64",
        ],
    ),
    "darwin_arm64": struct(
        release_platform = "macos-arm64",
        compatible_with = [
            "@platforms//os:macos",
            "@platforms//cpu:aarch64",
        ],
    ),
    "linux_amd64": struct(
        release_platform = "linux-amd64",
        compatible_with = [
            "@platforms//os:linux",
            "@platforms//cpu:x86_64",
        ],
    ),
    "linux_arm64": struct(
        release_platform = "linux-arm64",
        compatible_with = [
            "@platforms//os:linux",
            "@platforms//cpu:aarch64",
        ],
    ),
}

KubectlInfo = provider(
    doc = "Provide info for executing kubectl",
    fields = {
        "bin": "Executable kubectl binary",
    },
)

def _kubectl_toolchain_impl(ctx):
    binary = ctx.file.bin

    # Make the $(KUBECTL_BIN) variable available in places like genrules.
    # See https://docs.bazel.build/versions/main/be/make-variables.html#custom_variables
    template_variables = platform_common.TemplateVariableInfo({
        "KUBECTL_BIN": binary.path,
    })
    default_info = DefaultInfo(
        files = depset([binary]),
        runfiles = ctx.runfiles(files = [binary]),
    )
    kubectl_info = KubectlInfo(
        bin = binary,
    )

    # Export all the providers inside our ToolchainInfo
    # so the resolved_toolchain rule can grab and re-export them.
    toolchain_info = platform_common.ToolchainInfo(
        kubectlinfo = kubectl_info,
        template_variables = template_variables,
        default = default_info,
    )

    return [default_info, toolchain_info, template_variables]

kubectl_toolchain = rule(
    implementation = _kubectl_toolchain_impl,
    attrs = {
        "bin": attr.label(
            mandatory = True,
            allow_single_file = True,
            executable = True,
            cfg = "exec",
        ),
    },
)

def _kubectl_toolchains_repo_impl(rctx):
    # Expose a concrete toolchain which is the result of Bazel resolving the toolchain
    # for the execution or target platform.
    # Workaround for https://github.com/bazelbuild/bazel/issues/14009
    starlark_content = """# @generated by @rules_k8s_cd//kubectl_toolchain.bzl

# Forward all the providers
def _resolved_toolchain_impl(ctx):
    toolchain_info = ctx.toolchains["@rules_k8s_cd//lib:kubectl_toolchain_type"]
    return [
        toolchain_info,
        toolchain_info.default,
        toolchain_info.kubectlinfo,
        toolchain_info.template_variables,
    ]

# Copied from java_toolchain_alias
# https://cs.opensource.google/bazel/bazel/+/master:tools/jdk/java_toolchain_alias.bzl
resolved_toolchain = rule(
    implementation = _resolved_toolchain_impl,
    toolchains = ["@rules_k8s_cd//lib:kubectl_toolchain_type"],
)
"""
    rctx.file("defs.bzl", starlark_content)

    build_content = """# @generated by @rules_k8s_cd//lib/private:kubectl_toolchain.bzl
#
# These can be registered in the workspace file or passed to --extra_toolchains flag.
# By default all these toolchains are registered by the kubectl_register_toolchains macro
# so you don't normally need to interact with these targets.

load(":defs.bzl", "resolved_toolchain")

resolved_toolchain(name = "resolved_toolchain", visibility = ["//visibility:public"])

"""

    for [platform, meta] in KUBECTL_PLATFORMS.items():
        build_content += """
toolchain(
    name = "{platform}_toolchain",
    exec_compatible_with = {compatible_with},
    toolchain = "@{user_repository_name}_{platform}//:kubectl_toolchain",
    toolchain_type = "@rules_k8s_cd//lib:kubectl_toolchain_type",
)
""".format(
            platform = platform,
            user_repository_name = rctx.attr.user_repository_name,
            compatible_with = meta.compatible_with,
        )

    # Base BUILD file for this repository
    rctx.file("BUILD.bazel", build_content)

kubectl_toolchains_repo = repository_rule(
    _kubectl_toolchains_repo_impl,
    doc = """Creates a repository with toolchain definitions for all known platforms
     which can be registered or selected.""",
    attrs = {
        "user_repository_name": attr.string(doc = "Base name for toolchains repository"),
    },
)

def _kubectl_platform_repo_impl(rctx):
    is_windows = rctx.attr.platform.startswith("windows_")
    meta = KUBECTL_PLATFORMS[rctx.attr.platform]
    release_platform = meta.release_platform if hasattr(meta, "release_platform") else rctx.attr.platform
    download_toolchain_binary(
        rctx = rctx,
        toolchain_name = "kubectl",
        platform = rctx.attr.platform,
        binary = _binaries[rctx.attr.version][rctx.attr.platform],
    )

kubectl_platform_repo = repository_rule(
    implementation = _kubectl_platform_repo_impl,
    doc = "Fetch external tools needed for kubectl toolchain",
    attrs = {
        "platform": attr.string(mandatory = True, values = KUBECTL_PLATFORMS.keys()),
        "version": attr.string(mandatory = False, default = DEFAULT_KUBECTL_VERSION, values = _binaries.keys()),
    },
)

def _kubectl_host_alias_repo(rctx):
    ext = ".exe" if repo_utils.is_windows(rctx) else ""

    # Base BUILD file for this repository
    rctx.file("BUILD.bazel", """# @generated by @rules_k8s_cd//lib/private:kubectl_toolchain.bzl
package(default_visibility = ["//visibility:public"])

exports_files(["kubectl{ext}"])
""".format(
        ext = ext,
    ))

    rctx.symlink("../{name}_{platform}/kubectl{ext}".format(
        name = rctx.attr.name,
        platform = repo_utils.platform(rctx),
        ext = ext,
    ), "kubectl{ext}".format(ext = ext))

kubectl_host_alias_repo = repository_rule(
    _kubectl_host_alias_repo,
    doc = """Creates a repository with a shorter name meant for the host platform, which contains
    a BUILD.bazel file that exports symlinks to the host platform's binaries
    """,
)
