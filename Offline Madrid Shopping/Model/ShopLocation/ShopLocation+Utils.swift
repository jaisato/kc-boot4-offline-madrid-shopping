//
//  ShopLocation+Utils.swift
//  Offline Madrid Shopping
//
//  Created by Jairo on 24/7/17.
//  Copyright © 2017 JST. All rights reserved.
//

import CoreData
import UIKit

extension ShopLocation {

    public convenience init(from shopJson: ShopJson, context: NSManagedObjectContext) {
        self.init(context: context)
        
        let allowedChars = "-01234567890."
        
        var latString = (shopJson["gps_lat"] as? String) ?? ""
        latString = String(latString.characters.filter { allowedChars.characters.contains($0) })
        var lonString = (shopJson["gps_lon"] as? String) ?? ""
        lonString = String(lonString.characters.filter { allowedChars.characters.contains($0) })
        
        // A missing or malformed coordinate keeps the Core Data default (0)
        // instead of crashing the whole import. So does one out of range: the
        // model limits latitude to [-90, 90] and longitude to [-180, 180], and
        // a value outside failed validation on save, where saveContext ends
        // in fatalError.
        self.latitude = ShopLocation.coordinate(from: latString, limit: 90)
        self.longitude = ShopLocation.coordinate(from: lonString, limit: 180)
    }
    
    private static func coordinate(from text: String, limit: Double) -> Double {
        guard let value = Double(text), abs(value) <= limit else {
            return 0
        }
        return value
    }
    
    /// False when the shop came without usable coordinates: 0 is what init
    /// leaves for a missing, malformed or out of range value, and no shop of
    /// Madrid sits on the equator or on the Greenwich meridian.
    ///
    /// Both have to be known, not just one. Each coordinate falls back to 0 on
    /// its own, so a shop with a good "gps_lat" and a broken "gps_lon" (empty,
    /// or "-3,70" with a decimal comma, which the filter turns into an out of
    /// range -370) passed the old "either is not 0" test: its pin went to
    /// 40.4, 0, in the province of Castellón some 300 km east of Madrid,
    /// showAnnotations zoomed the map out to fit it, and a static map of that
    /// spot was downloaded as the shop's.
    var hasKnownCoordinates: Bool {
        return latitude != 0 && longitude != 0
    }
    
    func locationImage() -> UIImage? {
        var image: UIImage? = nil
        if let imageData = self.image?.data as Data? {
            image = UIImage(data: imageData)
        }
        
        if let mapImage = image {
            return mapImage
        }
        
        return UIImage(named: "staticmap-no-location")
    }
}
