//
//  ADTools.swift
//  Pricing_6140
//
//  Created by Txus Carrion on 18/2/16.
//  Copyright © 2016 Avery Dennison. All rights reserved.
//
//  Tools that could be used in any Pathfinder application

import Foundation
import UIKit

class ADTools: NSObject
{
    /*static let itemArchiveURL: NSURL =
     {
     let documentDirectory = NSFileManager.defaultManager().URLsForDirectory(NSSearchPathDirectory.ApplicationDirectory, inDomains: NSSearchPathDomainMask.UserDomainMask).first!
     //return documentDirectory.URLByAppendingPathComponent("items.archive")
     
     return documentDirectory
     }()
     */
    
    
    /**
     Function that returns the NSURL corresponding to a NSSearchPathDirectory directory folder
     
     - Parameter directorypath: The NSSearchPathDirectory we want to retrieve the NSURL from
     - Returns: the NSURL corresponding to the NSSearchPathDirectory directory folder
     */
    @objc class func pathURLWithDirectoryType(_ directorypath: FileManager.SearchPathDirectory) -> URL
    {
        return FileManager.default.urls(for: directorypath, in: FileManager.SearchPathDomainMask.userDomainMask).first!
    }
    
    /**
     Function that given a path and a extension to filter, returns all the contents of this path matching the extension
     
     - Parameters:
     - directoryPath: The NSSearchPathDirectory that we want to search for contents
     - withExtension: The extension of the files we want to retrieve (from all the possible files within the directory)
     - Returns: An [NSURL]? containing all the possible files matching the description
     */
    @objc class func getAllFilesFromDirectory(_ directoryPath: FileManager.SearchPathDirectory, withExtension ext: String) -> [URL]?
    {
        do
        {
            let directoryUrls = try  FileManager.default.contentsOfDirectory(at: self.pathURLWithDirectoryType(directoryPath), includingPropertiesForKeys: nil, options: FileManager.DirectoryEnumerationOptions())
            
            //print("All files in directory:\n\(directoryUrls)")
            
            let filteredFiles = directoryUrls.filter{ $0.pathExtension == ext }
            
            //print("Filtered Files (\(ext)):\n" + filteredFiles.description)
            
            return filteredFiles as [URL]
            
        } catch let error as NSError {
            print(error.localizedDescription)
        }
        
        return nil
    }
    
    ///
    /**
     Given a text file (.txt, .csv), we read all the contents of the file and given a separtor, store each block on an array of strings
     
     - Parameters:
     - filename: The file from which we want to retrieve all the contents
     - andSeparator: the separator we want to use to split the contents of the file
     - Returns: An array of Strings containing all the lines of the text file
     */
    class func arrayFromContentsOfFileWithName(_ filename: URL, andSeparator separator: String) throws -> [String]?
    {
        do
        {
            let content = try String(contentsOfFile: filename.path, encoding: String.Encoding.utf8)
            
            return content.components(separatedBy: separator)
        }
        catch let ohNo as NSError
        {
            print(ohNo.localizedDescription)
            throw ohNo
        }
    }
    
    /**
     A method to wrap the UIAlertController alert display with a default "ok" button to dismiss the alert.
     This method takes a message string to be displayed on the screen along with a Title for the alert view.
     
     - Parameters:
     - message: The string we want to show on the screen
     - withTitle: The Title we want to give to the Alert Controller
     - viewController: The view where we want the alert to be displayed
     */
    @objc class func alertPopUpWithMessage(_ message: String, withTitle title:String, viewController: UIViewController)
    {
        let ac = UIAlertController(title: title, message: message, preferredStyle: UIAlertController.Style.alert)
        
        let okAction = UIAlertAction(title: "Ok", style: .default, handler: nil)
        
        ac.addAction(okAction)
        viewController.present(ac, animated: true, completion: nil)
    }
    
    /**
     A method to wrap the UIAlertController alert display with a default "ok" button to dismiss the alert.
     It returns to the main view of the Navigation controller after dismissing the dialog
     This method takes a message string to be displayed on the screen along with a Title for the alert view.
     
     - Parameters:
     - message: The string we want to show on the screen
     - withTitle: The Title we want to give to the Alert Controller
     - viewController: The view where we want the alert to be displayed
     */
    @objc class func alertPopUpToMainWithMessage(_ message: String, withTitle title:String, viewController: UIViewController)
    {
        let ac = UIAlertController(title: title, message: message, preferredStyle: UIAlertController.Style.alert)
        
        let okAction = UIAlertAction(title: "Ok", style: .default, handler: {
            (action) -> Void in
            _ = viewController.navigationController?.popToRootViewController(animated: true)
        })
        
        ac.addAction(okAction)
        viewController.present(ac, animated: true, completion: nil)
    }
    
    ///Given a serial number and a local UDi number for the device, we create the encripted serialnumber for that UDI
    ///and we compare it to the given Serial to see if they are equal
    @objc class func verifySerialNumber(_ serialNumber: String, withUDI udi: String) -> Bool
    {
        var sikrit = "_XENAIANENAWAPI_"
        var ascii2 = [UInt32?](repeating: nil, count: udi.count)
        var add: UInt32 = 0
        var temp = ""
        
        if (sikrit.count < udi.count)
        {
            sikrit = sikrit.padding(toLength: udi.count, withPad: "_", startingAt: 0)
        }
        
        var indexSikrit2 = sikrit.unicodeScalars.startIndex
        
        for a in udi.unicodeScalars
        {
            add += a.value + sikrit.unicodeScalars[indexSikrit2].value
            
            indexSikrit2 = sikrit.unicodeScalars.index(after: indexSikrit2)
        }
        
        var index2 = udi.unicodeScalars.startIndex
        
        for i in 0 ..< udi.count
        {
            ascii2[i] = (udi.unicodeScalars[index2].value + add) / UInt32(i+1)
            index2 = udi.unicodeScalars.index(after: index2)
            
            temp = temp + "\(ascii2[i]!)"
        }
        
        return serialNumber == temp;
    }
    ///Given a UniqueIdentifierNumber, we generate the Serial associated after encripting the string
    @objc class func generateSerialFromUDI(_ udi: String) -> String
    {
        var sikrit = "_XENAIANENAWAPI_"
        var serial = ""
        var add: UInt32 = 0
        var ascii = [UInt32?](repeating: nil, count: udi.count)
        
        if (sikrit.count < udi.count)
        {
            sikrit = sikrit.padding(toLength: udi.count, withPad: "_", startingAt: 0)
        }
        
        var indexSikrit = sikrit.unicodeScalars.startIndex
        
        for a in udi.unicodeScalars
        {
            add += a.value + sikrit.unicodeScalars[indexSikrit].value
            indexSikrit = sikrit.unicodeScalars.index(after: indexSikrit)
        }
        
        var indexOSNumber = udi.unicodeScalars.startIndex
        
        for i in 0 ..< udi.unicodeScalars.count
        {
            ascii[i] = (udi.unicodeScalars[indexOSNumber].value + add) / UInt32(i+1)
            indexOSNumber = udi.unicodeScalars.index(after: indexOSNumber)
            
            serial += "\(ascii[i]!)"
        }
        
        //print(serial)
        
        return serial
    }
    ///We create a new OSVerified file with the UDI of the current device (so we register the application)
    @objc class func generateOSVerifiedFile()
    {
        let licenseFile = ADTools.pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("OSVerified.sys")
        let writeString = ADTools.generateSerialFromUDI((UIDevice.current.identifierForVendor?.uuidString)!)+"\r\n"
        
        do
        {
            try writeString.write(to: licenseFile, atomically: false, encoding: String.Encoding.utf8)
            
            // Config.sharedInstance.demoMode = false
            Config.sharedInstance.saveConfig()
        }
        catch let ohNo as NSError
        {
            print("Error while saving the OSVerified file: " + ohNo.localizedDescription)
        }
        
    }
    ///Given a string (supposedly containing true or false), we return the associated boolean
    @objc class func booleanFromString(_ value: String) -> Bool
    {
        return NSString(string: value).boolValue
    }
    
    ///Function that retrieves all the possible IPs of the System
    @objc class func getIFAddresses() -> [String]
    {
        var addresses = [String]()
        
        // Get list of all interfaces on the local machine:
        var ifaddr : UnsafeMutablePointer<ifaddrs>? = nil
        if getifaddrs(&ifaddr) == 0 {
            
            // For each interface ...
            var ptr = ifaddr
            while ptr != nil
            {
                defer { ptr = ptr?.pointee.ifa_next }
                
                let flags = Int32((ptr?.pointee.ifa_flags)!)
                var addr = ptr?.pointee.ifa_addr.pointee
                
                // Check for running IPv4, IPv6 interfaces. Skip the loopback interface.
                if (flags & (IFF_UP|IFF_RUNNING|IFF_LOOPBACK)) == (IFF_UP|IFF_RUNNING)
                {
                    if addr?.sa_family == UInt8(AF_INET) || addr?.sa_family == UInt8(AF_INET6)
                    {
                        // Convert interface address to a human readable string:
                        var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                        if (getnameinfo(&addr!, socklen_t((addr?.sa_len)!), &hostname, socklen_t(hostname.count),nil, socklen_t(0), NI_NUMERICHOST) == 0)
                        {
                            if let address = String.init(validatingUTF8: hostname)
                            {
                                addresses.append(address)
                            }
                        }
                    }
                }
            }
            freeifaddrs(ifaddr)
        }
        
        return addresses
    }
}
