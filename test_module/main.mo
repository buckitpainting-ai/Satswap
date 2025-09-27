import MyLib "my_lib/lib.mo"; actor { public func test() : async Text { MyLib.hello() }; }
