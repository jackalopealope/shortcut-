// RandomAd interchangeable core. Edit + push this file; the installed app
// fetches it fresh on every launch. No rebuild, no re-sign.
var CORE_VERSION = 6;

var ADVERTISERS = ["walmart.com","target.com","nike.com","bestbuy.com","homedepot.com",
 "lowes.com","costco.com","mcdonalds.com","adidas.com","samsung.com","apple.com",
 "lego.com","amazon.com","ikea.com","starbucks.com","dominos.com","ford.com",
 "toyota.com","disney.com","netflix.com","spotify.com","airbnb.com","booking.com","expedia.com",
 "pizzahut.com","tacobell.com","wendys.com","burgerking.com","subway.com","chipotle.com",
 "dunkindonuts.com","kfc.com","popeyes.com","arbys.com","sonicdrivein.com","dairyqueen.com",
 "kroger.com","walgreens.com","cvs.com","riteaid.com","dollargeneral.com","dollartree.com",
 "macys.com","kohls.com","nordstrom.com","gap.com","oldnavy.com","hm.com","zara.com",
 "nike.com","puma.com","newbalance.com","underarmour.com","lululemon.com","footlocker.com",
 "microsoft.com","google.com","meta.com","dell.com","hp.com","lenovo.com","asus.com",
 "lg.com","sony.com","bose.com","jbl.com","gopro.com","dyson.com","sharkninja.com",
 "chevrolet.com","honda.com","nissanusa.com","hyundaiusa.com","kia.com","jeep.com",
 "subaru.com","mazdausa.com","volkswagen.com","bmwusa.com","mercedes-benz.com","audiusa.com",
 "tesla.com","rivian.com","carmax.com","carvana.com","autozone.com","oreillyauto.com",
 "hilton.com","marriott.com","hyatt.com","ihg.com","wyndhamhotels.com","choicehotels.com",
 "delta.com","aa.com","united.com","southwest.com","jetblue.com","alaskaair.com",
 "hulu.com","hbo.com","paramountplus.com","peacocktv.com","disneyplus.com","primevideo.com",
 "xbox.com","playstation.com","nintendo.com","ea.com","ubisoft.com","epicgames.com",
 "roblox.com","minecraft.net","steam.com","twitch.tv","youtube.com","tiktok.com",
 "verizon.com","att.com","t-mobile.com","xfinity.com","spectrum.com","cox.com",
 "chase.com","bankofamerica.com","wellsfargo.com","capitalone.com","citi.com","amex.com",
 "paypal.com","venmo.com","cashapp.com","turbotax.com","hrblock.com","geico.com",
 "progressive.com","statefarm.com","allstate.com","libertymutual.com","usaa.com",
 "petsmart.com","petco.com","chewy.com","sephora.com","ulta.com","bathandbodyworks.com",
 "wayfair.com","overstock.com","chewy.com","etsy.com","ebay.com","shopify.com",
 "doordash.com","ubereats.com","grubhub.com","instacart.com","lyft.com","uber.com",
 "planetfitness.com","anytimefitness.com","peloton.com","fitbit.com","garmin.com",
 "coca-cola.com","pepsi.com","redbull.com","monsterenergy.com","gatorade.com",
 "hersheys.com","nestle.com","kraftheinzcompany.com","generalmills.com","kelloggs.com"];

function pick(a) { return a[Math.floor(Math.random() * a.length)]; }

// Called by the native shell each time the button is tapped.
// Returns a JSON string describing one fetch plan.
function plan() {
  var advertiser = pick(ADVERTISERS);
  var format = pick([2, 2, 3]); // 2 = image, 3 = video (1 = text, excluded: renders like a screenshot)
  return JSON.stringify({
    coreVersion: CORE_VERSION,
    advertiser: advertiser,
    format: format,
    tries: 12,
    endpoint: "https://adstransparency.google.com/anji/_/rpc/SearchService/SearchCreatives?authuser=",
    payload: JSON.stringify({"2":40,"3":{"4":format,"8":[2840],
      "12":{"1":advertiser,"2":true}},"7":{"1":1,"2":0,"3":2840}}),
    imagePattern: "(?:https://tpc\\.googlesyndication\\.com/(?:archive/)?simgad/[0-9]+|https://displayads-formats\\.googleusercontent\\.com/ads/preview/content\\.js[^\"'\\s<]*)",
    videoPattern: "https://displayads-formats\\.googleusercontent\\.com/ads/preview/content\\.js[^\"'\\s<]*",
    bundlePattern: "https://[^\"'\\s\\\\]+\\.mp4[^\"'\\s\\\\]*",
    // Image quality filters, tuned here so changes are a core swap,
    // not a rebuild. whiteMax/flatMax: reject if that share of sampled
    // pixels is near-white / one dominant color. rejectAlpha: logo PNGs.
    // rejectStills: video plans never accept thumbnail images.
    filters: { whiteMax: 0.80, flatMax: 0.65, rejectAlpha: true, rejectStills: true },
    messageBody: "",
    fetchLabel: "Random Ad",
    sendLabel: "Send"
  });
}
