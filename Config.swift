//
//  Config.swift
//  Real Satellite Speed
//
//  Created by Txus C on 1/3/16.
//  Copyright © 2016 Avery Dennison. All rights reserved.
//

import Foundation
import CoreLocation

class Config: NSObject
{
    @objc static let sharedInstance = Config()
    
    //3e671ce086f2e40b6c5173a69dad09ab iphone7
    //94fe6e0a5d7234dbf5ad3e9a756d037a iphone4s
    //d60483e2da5a6dd1e98c1c4125c43fbd ipad2
    //92a03ffa24df9aab0ea8eb7412692c71 iphone10
    static let GoogleAddsTestDevice = ["d60483e2da5a6dd1e98c1c4125c43fbd","94fe6e0a5d7234dbf5ad3e9a756d037a","94fe6e0a5d7234dbf5ad3e9a756d037a","92a03ffa24df9aab0ea8eb7412692c71"]

    /// The application is running in demo Mode?  For now we dont save the state on the config file...Its just to inform the rest of the modules of the application if needed
    @objc var demoMode = true
    /// Unit selected on the segmented control 0 = km/h, 1 = miles/h, 2 = m/s
    @objc var unitSelected : Int = 0
    @objc var alarmSet: Bool = false
    @objc var alarmSpeed: String = "0"
    
    @objc var currentLocation: CLLocation?

    private override init() {
        super.init()
        self.loadConfig()
    }
    
    ///Loads the current configuration from a text file (Config.txt) and stores the information on the struct variables
    @objc func loadConfig()
    {
        let configFile = ADTools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("Config.txt")
        
        if( FileManager.default.fileExists(atPath: configFile.path))
        {
            do				
            {
                if let fields = try ADTools.arrayFromContentsOfFileWithName(configFile, andSeparator: "\n")
                {
                    for item in fields
                    {
                        if( item.contains("=") )
                        {
                            let values = item.components(separatedBy: "=")
                            let value0 = values[0].trimmingCharacters(in: CharacterSet.whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\t\r"))
                            let value1 = values[1].trimmingCharacters(in: CharacterSet.whitespaces).trimmingCharacters(in: CharacterSet(charactersIn: "\t\r"))
                            
                            switch (value0)
                            {
                                case "Unit Selected":
                                    self.unitSelected = Int(value1)!
                                case "Alarm Set":
                                    self.alarmSet = NSString(string: value1).boolValue
                                case "Alarm Speed":
                                    self.alarmSpeed = value1
                                default:
                                break
                            }
                        }
                    }
                }
            }
            catch let ohNo as NSError
            {
                print("Error while reading config file: " + ohNo.localizedDescription)
            }
        }
    }
    
    ///saves the current config into a text file (Config.txt)
    @objc func saveConfig()
    {
        let configFile = ADTools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("Config.txt")
        
        var writeString = "Unit Selected = \(self.unitSelected)\n"
        writeString += "Alarm Set = \(self.alarmSet)\n"
        writeString += "Alarm Speed = \(self.alarmSpeed)\n"
       
        do
        {
            try writeString.write(to: configFile, atomically: false, encoding: String.Encoding.utf8)
        }
        catch let ohNo as NSError
        {
            print("Error while saving the config.txt file: " + ohNo.localizedDescription)
        }
    }
    
}
