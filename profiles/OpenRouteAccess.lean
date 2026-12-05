namespace OpenPremise.RouteAccess

/-- The finite access policy for public and protected routes. -/
def requiredAccess (protectedRoute signedIn : Bool) : Bool :=
  !protectedRoute || signedIn

end OpenPremise.RouteAccess
