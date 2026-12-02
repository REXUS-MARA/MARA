    module Mara {
        @ INA-228 Current and voltage sensor with I2C
        active component INA228 {

            @ Port for I2C bus communication
            output port busWriteRead: Drv.I2cWriteRead

            @ Port for I2C bus communication
            output port busWrite: Drv.I2c

            @ Sync port, grandfathered in from LTR-303
            sync input port run: Svc.Sched

            @ port for periodic telemetry reading
            sync input port telemetryReport: Svc.Sched

            @ output port for overcurrent alert
            output port overcurrentAlert: Fw.Signal

            @ Telemetry reading for current/voltage data
            telemetry Reading: INAData

            @ overcurrent protection
            param OVERCURRENT: F32 default 2.5
            param OVERCURRENT_READINGS: U8 default 2


            @ I2C error event, grandfathered in from LTR-303
            event I2cError(
                address: U32,
                status: Drv.I2cStatus
            ) severity warning high format "I2C error on address {} with status {}" throttle 2 every { seconds = 1}
            event overcurrent() \
            severity warning high format "OVERCURRENT"

            event initReport(
                address: U8,
            ) severity activity high \
            format "INA on address {} initialized"

            event telemetryReport(
                voltage: F32
                current: F32
            ) severity activity low format "Averaged data: {} V, {} A"

            @ Command to force a RESET
            async command RESET()

            @ I2CSensor SM instance
            state machine instance INAStateMachine: INAStateMachine

            @ Port for current time
            time get port timeCaller

            @ Enables command handling
            import Fw.Command

            @ Enables event handling
            import Fw.Event

            @ Enables Telemetry
            import Fw.Channel

            param get port prmGetOut
            param set port prmSetOut

            @data products for storing the current voltage sensor readings
            product record INARecord: INADataTimed id 0
            product container INAContainer id 0 default priority 10
            product get port productGetOut
            product send port productSendOut

            event DpMemoryFailure(allocationSize: FwSizeType) \
                severity warning high \
                format "Memory allocation of size {} for data product container for INA failed" \
                throttle 2
        }
    }
