//
//  ADTools.swift
//  Pricing_6140
//
//  Created by Txus Carrion on 18/2/16.
//  Copyright © 2016 Avery Dennison. All rights reserved.
//
//  Tools that could be used in any application

import Foundation
import UIKit

class ADTools {

    // MARK: - File utilities

    /// Returns the URL for a given search path directory
    class func pathURLWithDirectoryType(_ directorypath: FileManager.SearchPathDirectory) -> URL {
        return FileManager.default.urls(for: directorypath, in: .userDomainMask).first!
    }

    /// Returns all files in a directory matching a given extension
    class func getAllFilesFromDirectory(_ directoryPath: FileManager.SearchPathDirectory, withExtension ext: String) -> [URL]? {
        do {
            let directoryUrls = try FileManager.default.contentsOfDirectory(
                at: pathURLWithDirectoryType(directoryPath),
                includingPropertiesForKeys: nil,
                options: []
            )
            return directoryUrls.filter { $0.pathExtension == ext }
        } catch {
            print(error.localizedDescription)
            return nil
        }
    }

    /// Reads a text file and splits it by a separator, returning an array of strings
    class func arrayFromContentsOfFileWithName(_ filename: URL, andSeparator separator: String) throws -> [String]? {
        let content = try String(contentsOfFile: filename.path, encoding: .utf8)
        return content.components(separatedBy: separator)
    }

    // MARK: - Alert helpers

    /// Shows a simple alert with an OK button
    class func alertPopUpWithMessage(_ message: String, withTitle title: String, viewController: UIViewController) {
        let ac = UIAlertController(title: title, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "Ok", style: .default))
        viewController.present(ac, animated: true)
    }

    /// Shows an alert with an OK button that pops to root after dismissal
    class func alertPopUpToMainWithMessage(_ message: String, withTitle title: String, viewController: UIViewController) {
        let ac = UIAlertController(title: title, message: message, preferredStyle: .alert)
        ac.addAction(UIAlertAction(title: "Ok", style: .default) { _ in
            _ = viewController.navigationController?.popToRootViewController(animated: true)
        })
        viewController.present(ac, animated: true)
    }

    // MARK: - Serial number helpers

    /// Verifies a serial number against a UDI
    class func verifySerialNumber(_ serialNumber: String, withUDI udi: String) -> Bool {
        return serialNumber == generateSerialFromUDI(udi)
    }

    /// Generates a serial number from a UDI string
    class func generateSerialFromUDI(_ udi: String) -> String {
        var sikrit = "_XENAIANENAWAPI_"
        if sikrit.count < udi.count {
            sikrit = sikrit.padding(toLength: udi.count, withPad: "_", startingAt: 0)
        }

        let udiScalars    = Array(udi.unicodeScalars)
        let sikritScalars = Array(sikrit.unicodeScalars)
        let add: UInt32   = zip(udiScalars, sikritScalars).reduce(0) { $0 + $1.0.value + $1.1.value }

        return udiScalars.enumerated().map { i, scalar in
            "\((scalar.value + add) / UInt32(i + 1))"
        }.joined()
    }

    /// Creates an OSVerified file with the current device's vendor UUID
    class func generateOSVerifiedFile() {
        let licenseFile = pathURLWithDirectoryType(.documentDirectory).appendingPathComponent("OSVerified.sys")
        guard let vendorID = UIDevice.current.identifierForVendor?.uuidString else { return }
        let writeString = generateSerialFromUDI(vendorID) + "\r\n"

        do {
            try writeString.write(to: licenseFile, atomically: false, encoding: .utf8)
            Config.sharedInstance.saveConfig()
        } catch {
            print("Error saving OSVerified file: \(error.localizedDescription)")
        }
    }

    /// Converts a string to Bool
    class func booleanFromString(_ value: String) -> Bool {
        return NSString(string: value).boolValue
    }

    // MARK: - Network

    /// Returns all current IP addresses of the device
    class func getIFAddresses() -> [String] {
        var addresses = [String]()
        var ifaddr: UnsafeMutablePointer<ifaddrs>? = nil

        guard getifaddrs(&ifaddr) == 0 else { return addresses }
        defer { freeifaddrs(ifaddr) }

        var ptr = ifaddr
        while let current = ptr {
            defer { ptr = current.pointee.ifa_next }

            let flags = Int32(current.pointee.ifa_flags)
            var addr  = current.pointee.ifa_addr.pointee

            guard (flags & (IFF_UP | IFF_RUNNING | IFF_LOOPBACK)) == (IFF_UP | IFF_RUNNING),
                  addr.sa_family == UInt8(AF_INET) || addr.sa_family == UInt8(AF_INET6)
            else { continue }

            var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
            if getnameinfo(&addr, socklen_t(addr.sa_len), &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0,
               let address = String(validatingUTF8: hostname) {
                addresses.append(address)
            }
        }

        return addresses
    }
}
