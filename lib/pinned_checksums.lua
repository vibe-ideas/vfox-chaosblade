-- Initial plugin SHA-256 pins (2026-12-30), not upstream signatures. These releases
-- publish neither checksums.txt nor a GitHub asset digest. For each Linux archive,
-- the name, asset ID and byte count were checked against the release metadata at
-- https://api.github.com/repos/chaosblade-io/chaosblade/releases?per_page=100
-- and the bytes hashed as served over HTTPS, without extracting the archive:
-- https://github.com/chaosblade-io/chaosblade/releases/download/v<version>/<filename>
return {
    ["chaosblade-1.7.4-linux-amd64.tar.gz"] = "bab6a1def7b81c0decc4038a6aac5fce2cbc86322a35db283b73b5531562fd7c", -- 57380052 bytes, asset 177625380
    ["chaosblade-1.7.4-linux-arm64.tar.gz"] = "2b30ed6ef32f67533e65c6dcda1d1844777db71491269a102f984bd2bda30bac", -- 60729626 bytes, asset 182704451
    ["chaosblade-1.7.3-linux-amd64.tar.gz"] = "ac8d9f4a7476881330d7dc870ad8ae2e13d9aee487dbd88090f21fec21d4be02", -- 53595450 bytes, asset 143376452
    ["chaosblade-1.7.2-linux-amd64.tar.gz"] = "94214d09b6c454065592267df682a45409bc74b2f2cf840bdfc9eb77ccccfbdc", -- 60939786 bytes, asset 108834188
    ["chaosblade-1.7.1-linux-amd64.tar.gz"] = "4433b64a8e87f2b51a65365a10374efd652391ad67af7710aae159a66dbc2d6b", -- 56004870 bytes, asset 88303124
    ["chaosblade-1.7.1-linux-arm64.tar.gz"] = "972ffd784f1f35a470cb0308ec112e763ee114a2268b4442f640510b96a88109", -- 64681232 bytes, asset 88303128
    ["chaosblade-1.7.0-linux-amd64.tar.gz"] = "95e5b226b2ce0dfe04343c6005602f79a31aacacb48f0bbc1f58329dbc69c0f8", -- 53765642 bytes, asset 76994853
    ["chaosblade-1.7.0-linux-arm64.tar.gz"] = "34910450cd9dba726655c7ef0f60fe4d06d2dbe024a64d152d113716cff2084e", -- 51333945 bytes, asset 76999975
    ["chaosblade-1.6.1-linux-amd64.tar.gz"] = "7181cf135c622a2c2195010db5e08d5d2af33f9f34a80e27369287de369cb279", -- 58027189 bytes, asset 69991618
    ["chaosblade-1.6.1-linux-arm64.tar.gz"] = "2d65026b1bdef7e38ac41f7d7f74693aac0c1632a860ab47585740b7765a9854", -- 46827251 bytes, asset 69995991
    ["chaosblade-1.5.0-linux-amd64.tar.gz"] = "b5ad725289ee8919d30a0afe03182ef16f45f7dc756ea24887721f735c4e1e99", -- 109959406 bytes, asset 53171897
    ["chaosblade-1.5.0-linux-arm64.tar.gz"] = "0cc8a029526ea5196df84d1d5cf5266d980f57b18c498e1b6bdec44c7fbadd44", -- 103799159 bytes, asset 53171927
    ["chaosblade-1.3.0-linux-amd64.tar.gz"] = "f98ce5e85b489c80da83ef758f72a0327e0f03f834d4b4b8c278b74e4379b450", -- 89534024 bytes, asset 41781134
    ["chaosblade-1.2.0-linux-amd64.tar.gz"] = "e2b4eddfd502d8fddf93a19b339b39a4085d4a85b0e64155df62130246c30861", -- 86408831 bytes, asset 37833390
    ["chaosblade-1.0.0-linux-amd64.tar.gz"] = "42187b28dabf6e37c706c011cc13b1b0570a850b1a4064058d9c691ed6d5b9d1", -- 79639282 bytes, asset 33690558
    ["chaosblade-0.10.0-linux-amd64.tar.gz"] = "bb9eae0334c4c90ad0fbdc85fa698d05408cc2f1bc75ff6d4c1a43ddbfda8a8b", -- 84001855 bytes, asset 33682997
    ["chaosblade-0.9.0-linux-amd64.tar.gz"] = "ad7a98c9dc0e279902bd5df7d6f80293c6302910ac430507dc6701f416998779", -- 78057136 bytes, asset 28407812
    ["chaosblade-0.9.0-linux-arm64.tar.gz"] = "12cb7bf90e08d58e9cb132d45cdcd16239b7d3b54edc77092e6ac4524559eab9", -- 74002749 bytes, asset 28437886
    ["chaosblade-0.8.0-linux-amd64.tar.gz"] = "0bad7d4b0f570d692a248b95677245d884d86a2df7279b01477476b46f340173", -- 78057182 bytes, asset 27867224
    ["chaosblade-0.7.0-linux-amd64.tar.gz"] = "1096fd7998943b24e6f530c8f453231fed7fdafd2fae45831487c69d8a18c265", -- 91820151 bytes, asset 26270114
    ["chaosblade-0.7.0-linux-arm64.tar.gz"] = "68612bc95bf3becc0965122faf02a4a9fd0e7fc1843e84ce45328f2772e3f305", -- 81611009 bytes, asset 26311065
    ["chaosblade-0.6.0-linux-amd64.tar.gz"] = "f5a400668efc210325e1a73a427fcef989b96377283668fe69ad2b0f65e9fe3b", -- 104851908 bytes, asset 21100457
    ["chaosblade-0.5.0-linux-amd64.tar.gz"] = "cbddfd96d081fa99fd6313a4da4821d2526e17eead0f3c59c5edde4140ef36f4", -- 112641044 bytes, asset 17862769
    ["chaosblade-0.4.0-linux-amd64.tar.gz"] = "a75b7213107f1368162bd5a4339633189d074845c37646003eb403147898e330", -- 88644288 bytes, asset 16604774
}
