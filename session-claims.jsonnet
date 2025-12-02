local claims = std.extVar('claims');
local session = std.extVar('session');

{
  claims: {
    // Include all default claims
    jti: claims.jti,
    iss: claims.iss,
    exp: claims.exp,
    sub: claims.sub,
    sid: claims.sid,
    nbf: claims.nbf,
    iat: claims.iat,
    
    // Add custom claims for Hasura integration
    "https://hasura.io/jwt/claims": {
      "x-hasura-allowed-roles": ["user"],
      "x-hasura-default-role": "user",
      "x-hasura-user-id": session.identity.external_id,
    }
  }
}
