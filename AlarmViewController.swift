//
//  AlarmViewController.swift
//  Real Satellite Speed
//
//  Created by Txus C on 22/6/16.
//  Copyright © 2016 Nena Wapi Corp. All rights reserved.
//

import UIKit
import CoreLocation
import Firebase

class AlarmViewController: UIViewController, UITextFieldDelegate
{
    @IBOutlet var alarmSwitch: UISwitch!
    @IBOutlet var speedTextBox: UITextField!
    @IBOutlet var speedUpDown: UIStepper!
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var leftBorderLayoutConstraint: NSLayoutConstraint!
    @IBOutlet var rightBorderLayoutConstraint: NSLayoutConstraint!
    
    // MARK: ************ ACTIONS **************
    @IBAction func alarmSwitchValueChanged(sender: UISwitch)
    {
        Config.sharedInstance.alarmSet = alarmSwitch.isOn
        Config.sharedInstance.saveConfig()
    }
    @IBAction func dismissKeyboard(sender: UITapGestureRecognizer)
    {
        view.endEditing(true)
    }
    
    @IBAction func stepperValueChanged(sender: UIStepper)
    {
        speedTextBox.text = "\(Int(speedUpDown.value))"
        Config.sharedInstance.alarmSpeed = speedTextBox.text!
        Config.sharedInstance.saveConfig()
    }

    
    
    // MARK: ********** Overrides **************
    override func viewDidLoad() {
        super.viewDidLoad()

        self.addDoneButtonOnKeyboard()
        
        if(Config.sharedInstance.demoMode)
        {
            self.loadGoogleAddBanner()
        }
        else
        {
            self.GoogleBannerView.isHidden = true;
        }

    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    override func viewWillAppear(_ animated: Bool)
    {
        super.viewWillAppear(animated)
        
        leftBorderLayoutConstraint.constant += view.bounds.width
        rightBorderLayoutConstraint.constant -= view.bounds.width
        
        if let alarmSpeed = Double(Config.sharedInstance.alarmSpeed)
        {
            if(alarmSpeed > 0)
            {
            speedTextBox.text = Config.sharedInstance.alarmSpeed
            speedUpDown.value = Double(Config.sharedInstance.alarmSpeed)!
            alarmSwitch.isOn = Config.sharedInstance.alarmSet
            }
            else
            {
                speedTextBox.text = "100"
                speedUpDown.value = 100.0
                alarmSwitch.isOn = false
                Config.sharedInstance.alarmSpeed = "100"
                
                Config.sharedInstance.saveConfig()
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        UIView.animate(withDuration: 0.8, delay: 0.0, options: UIView.AnimationOptions.curveEaseOut, animations: {
            self.leftBorderLayoutConstraint.constant -= abs(self.leftBorderLayoutConstraint.constant)//self.view.bounds.width
            self.view.layoutIfNeeded()
            }, completion: nil)
        
        UIView.animate(withDuration: 0.8, delay: 0.0, options: UIView.AnimationOptions.curveEaseOut, animations: {
            self.rightBorderLayoutConstraint.constant += abs(self.rightBorderLayoutConstraint.constant)//self.view.bounds.width
            self.view.layoutIfNeeded()
            }, completion: nil)
    }
    
    // MARK: *********** Calculations ************
    /// Adding a Done/cancel bar on top of the pad number keyboard
    @objc func addDoneButtonOnKeyboard()
    {
        let doneToolbar: UIToolbar = UIToolbar(frame: CGRect(origin: CGPoint(x: 0,y :0), size: CGSize(width: 320, height: 50)))
        doneToolbar.barStyle = UIBarStyle.default
        
        // let flexSpace = UIBarButtonItem(barButtonSystemItem: UIBarButtonSystemItem.FlexibleSpace, target: nil, action: nil)
        let cancel: UIBarButtonItem = UIBarButtonItem(title: "Cancel", style: UIBarButtonItem.Style.done, target: self, action: #selector(AlarmViewController.cancelKeybButtonAction))
        let flexSpace = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: nil, action: nil)
        let done: UIBarButtonItem = UIBarButtonItem(title: "Done", style: UIBarButtonItem.Style.done, target: self, action: #selector(AlarmViewController.doneKeybButtonAction))
        
        var items: [UIBarButtonItem] = []
        items.append(cancel)
        items.append(flexSpace)
        items.append(done)
        
        doneToolbar.items = items
        doneToolbar.sizeToFit()
        
        self.speedTextBox.inputAccessoryView = doneToolbar
    }
    
    @objc func loadGoogleAddBanner()
    {
        let request = GADRequest()
        
        if let currentLocation = Config.sharedInstance.currentLocation
        {
            request.setLocationWithLatitude(CGFloat(currentLocation.coordinate.latitude),
                                            longitude: CGFloat(currentLocation.coordinate.longitude),
                                            accuracy: CGFloat(currentLocation.horizontalAccuracy))
        }
        
        GADMobileAds.sharedInstance().requestConfiguration.testDeviceIdentifiers = Config.GoogleAddsTestDevice
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/1417181869"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
    }

    
    // MARK: ************* Delegates **************
    /// Done button from the custom bar on the Numeric PAD
    @objc func doneKeybButtonAction()
    {
        //self.barcodeTextBox.resignFirstResponder()
        self.speedTextBox.resignFirstResponder()
        
        if((self.speedTextBox?.text != "") && (Double(self.speedTextBox.text!)! > 0))
        {
            Config.sharedInstance.alarmSpeed = self.speedTextBox.text!
            speedUpDown.value = Double(Config.sharedInstance.alarmSpeed)!
            Config.sharedInstance.saveConfig()
        }
    }
    /// Cancel button from the custom bar on the Numeric PAD
    @objc func cancelKeybButtonAction()
    {
        self.speedTextBox.text = "\(Config.sharedInstance.alarmSpeed)"
        Config.sharedInstance.saveConfig()
        self.speedTextBox.resignFirstResponder()
    } 

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepareForSegue(segue: UIStoryboardSegue, sender: AnyObject?) {
        // Get the new view controller using segue.destinationViewController.
        // Pass the selected object to the new view controller.
    }
    */

}
