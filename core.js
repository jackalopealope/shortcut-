// RandomAd interchangeable core. Edit + push this file; the installed app
// fetches it fresh on every launch. No rebuild, no re-sign.
var CORE_VERSION = 2;

var ADVERTISERS = ["walmart.com","target.com","nike.com","bestbuy.com","homedepot.com",
 "lowes.com","costco.com","mcdonalds.com","adidas.com","samsung.com","apple.com",
 "lego.com","amazon.com","ikea.com","starbucks.com","dominos.com","ford.com",
 "toyota.com","disney.com","netflix.com","spotify.com","airbnb.com","booking.com","expedia.com"];

function pick(a) { return a[Math.floor(Math.random() * a.length)]; }

// Called by the native shell each time the button is tapped.
// Returns a JSON string describing one fetch plan.
function plan() {
  var advertiser = pick(ADVERTISERS);
  var format = pick([2, 3]); // 2 = image, 3 = video (1 = text, excluded: renders like a screenshot)
  return JSON.stringify({
    coreVersion: CORE_VERSION,
    advertiser: advertiser,
    format: format,
    tries: 6,
    endpoint: "https://adstransparency.google.com/anji/_/rpc/SearchService/SearchCreatives?authuser=",
    payload: JSON.stringify({"2":40,"3":{"4":format,"8":[2840],
      "12":{"1":advertiser,"2":true}},"7":{"1":1,"2":0,"3":2840}}),
    imagePattern: "https://tpc\\.googlesyndication\\.com/(?:archive/)?simgad/[0-9]+",
    videoPattern: "https://displayads-formats\\.googleusercontent\\.com/ads/preview/content\\.js[^\"'\\s<]*",
    bundlePattern: "https://[^\"'\\s\\\\]+\\.mp4[^\"'\\s\\\\]*",
    messageBody: "random ad",
    fetchLabel: "Random Ad",
    sendLabel: "Send to Connor"
  });
}
