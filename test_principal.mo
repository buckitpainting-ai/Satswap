import Principal "mo:base/Principal";

actor TestPrincipal {
  private transient let testPrincipal: Principal = Principal.fromText("b74jr-izcdv-6q5c7-lgjsl-7knzu-zzhi2-z6nzd-gmlhn-3dz3f-d3uq2-cae");
  
  public func getPrincipal() : async Principal {
    testPrincipal
  };
}
