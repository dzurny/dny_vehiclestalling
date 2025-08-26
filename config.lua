Config = {
    MinimumSpeedForStalling = 30, -- in MPH
    StallingDuration = 10, -- in seconds
    DizzyEffectDuration = 5, 
    MinHealthDifference = 3,
    DizzyEffectIntensity = 2,
    
    StallingCooldown = 10, 
    
    Notifications = {
        MotorStalled = {
            title = "Motor Zhasl",
            description = "Motor je zhaslý po kolízii",
            type = "error",
            duration = 5000
        },
        MotorRestarted = {
            title = "Motor Spustený",
            description = "Motor bol úspešne spustený",
            type = "success",
            duration = 3000
        }
    }
}
