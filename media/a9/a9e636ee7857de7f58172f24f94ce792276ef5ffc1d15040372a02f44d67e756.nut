
//リージョンに合わせた年齢制限を返します
function GetContentRestrictionRegion()
{
  return {
    defaultAgeRestriction = 15,  // デフォルト年齢制限(歳) 15:C
    ageRestriction = [          // (SceNpAgeRestriction)
      { // 日本
        countryCode = "jp",     // 国・地域コード(ISO 3166-1 : 2byte)
        age         = 15,        // 年齢制限(歳) 15:C
      },
    ],
  };
}
