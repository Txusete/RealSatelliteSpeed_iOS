//
//  SpeedViewController.swift
//  Real Satellite Speed
//
//  Created by Txus C on 21/6/16.
//  Copyright © 2016 Nena Wapi Corp. All rights reserved.
//

import UIKit
import CoreLocation
import HealthKit
import AVFoundation  //play multimedia content
import Firebase

class SpeedViewController: UIViewController
{
    @IBOutlet var leftMarginSelectorConstraint: NSLayoutConstraint!
    @IBOutlet var speedLabel: UILabel!
    @IBOutlet var altitudeLabel: UILabel!
    @IBOutlet var GoogleBannerView: GADBannerView!
    @IBOutlet var unitsSegmentedControl: UISegmentedControl!
    
    @objc lazy var locationManager: CLLocationManager = {
        var _locationManager = CLLocationManager()
        _locationManager.delegate = self
        _locationManager.desiredAccuracy = kCLLocationAccuracyBest
        _locationManager.activityType = .fitness
        
        // Movement threshold for new events
        _locationManager.distanceFilter = 3.0
        return _locationManager
    }()
    
    @objc let soundFileURL = Bundle.main.url(forResource: "incorrect", withExtension:"wav")
    @objc var audioplayer: AVAudioPlayer?
    
    @objc lazy var timer = Timer()
    
    // MARK: ***************  Actions ***************
    @IBAction func unitSegmentControl(sender: UISegmentedControl)
    {
        Config.sharedInstance.unitSelected = unitsSegmentedControl.selectedSegmentIndex
        Config.sharedInstance.saveConfig()
    }
    
    
    // MARK: ***************  Overrides *************
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        unitsSegmentedControl.selectedSegmentIndex = Config.sharedInstance.unitSelected
        
        locationManager.requestAlwaysAuthorization()
        
        leftMarginSelectorConstraint.constant += view.bounds.width
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        UIView.animate(withDuration: 0.8, delay: 0.0, options: UIView.AnimationOptions.curveEaseOut, animations: {
            self.leftMarginSelectorConstraint.constant -= abs(self.leftMarginSelectorConstraint.constant)//self.view.bounds.width
            self.view.layoutIfNeeded()
            }, completion: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        timer = Timer.scheduledTimer(timeInterval: 1,
                                                       target: self,
                                                       selector: #selector(SpeedViewController.eachSecond(timer:)),
                                                       userInfo: nil,
                                                       repeats: true)
        
        if(Config.sharedInstance.demoMode)
        {
            self.loadGoogleAddBanner()
        }
        else
        {
            self.GoogleBannerView.isHidden = true;
        }
        
        //load the sound to be played
        
            if let soundFile = soundFileURL
            {
                do
                {
                    audioplayer = try AVAudioPlayer(contentsOf: soundFile)
                    
                    audioplayer?.prepareToPlay()
                    audioplayer?.numberOfLoops = 0
                }
                catch let ohNo as NSError
                {
                    print("error loading sound file: " + ohNo.localizedDescription)
                }
        }
        
        self.speedLabel.text = "0.00"
        self.altitudeLabel.text = "0.0"
        startLocationUpdates()

        // Do any additional setup after loading the view.
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer.invalidate()
    }
    
    // MARK: *************** Calculations **************
    @objc func eachSecond(timer: Timer)
    {
        //locationManager.
    }
    
    @objc func startLocationUpdates() {
        // Here, the location manager will be lazily instantiated
        locationManager.startUpdatingLocation()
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
        GoogleBannerView.adUnitID = "ca-app-pub-2234749939542398/1411155468"
        GoogleBannerView.rootViewController = self
        GoogleBannerView.load(request)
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

// MARK: - CLLocationManagerDelegate
extension SpeedViewController: CLLocationManagerDelegate
{
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation])
    {
        let location = locations.last!
        let altitude = Int(location.altitude)
        
        //kph = * 3.6
        //mph = * 2.236936
        Config.sharedInstance.currentLocation = locations.last!
        
        if(location.speed > 0)
        {
            switch unitsSegmentedControl.selectedSegmentIndex
            {
                case 0: // km/h
                    speedLabel.text = "\(round(location.speed*10*3.6)/10)"    //*10/10 we only allow 1 decimal
                case 1: // miles/h
                    speedLabel.text = "\(round(location.speed*10*2.236936)/10)"   //*10/10 we only allow 1 decimal
                case 2: // m/s
                    speedLabel.text = "\(round(location.speed*10)/10)"
                default:
                    break
            }
            
            if(speedLabel.text?.count == 3)
            {
                //we show more precision when going low speed
                switch unitsSegmentedControl.selectedSegmentIndex
                {
                case 0: // km/h
                    speedLabel.text = "\(round(location.speed*100*3.6)/100)"    //*100/100 we only allow 2 decimal
                case 1: // miles/h
                    speedLabel.text = "\(round(location.speed*100*2.236936)/100)"   //*100/100 we only allow 2 decimal
                case 2: // m/s
                    speedLabel.text = "\(round(location.speed*100)/100)"
                default:
                    break
                }
            }
        }
        else
        {
            speedLabel.text = "0.00"
        }
        altitudeLabel.text = "Altitude: \(altitude) m"
        
      //  print(Double(speedLabel.text!))
       // print(Double(Config.sharedInstance.alarmSpeed))
        
        if(Config.sharedInstance.alarmSet)
        {
            if let speed1 = Double(speedLabel.text!)
            {
                if let speed2 = Double(Config.sharedInstance.alarmSpeed)
                {
                    if( speed1 >= speed2 )
                    {
                        audioplayer?.play()
                    }
                }
            }
        }        
    }
}
