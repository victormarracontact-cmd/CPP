# CPP App Debug Guide

This guide explains how to use the comprehensive debugging features built into the CPP app for development and testing purposes.

## 🐛 Debug Features Overview

The CPP app includes a robust debugging system that helps developers and testers monitor app performance, track user actions, and troubleshoot issues.

## 🚀 How to Access Debug Features

### 1. Debug Panel (Full Access)
- **Access**: Tap the menu button (⋯) in the top-left corner of the main view
- **Select**: "Debug Panel" from the menu
- **Features**: Full debugging interface with logs, metrics, and controls

### 2. Debug Info Overlay (Quick Access)
- **Location**: Bottom-right corner of the main view (only visible when debug mode is enabled)
- **Tap**: To expand and see key debug information
- **Shows**: Debug status, log count, memory usage, battery level

## 🔧 Debug Panel Features

### Quick Actions
- **Clear Logs**: Remove all debug logs
- **Test Notification**: Send a test notification (1 minute delay)
- **Reset Onboarding**: Reset the onboarding flow
- **Export Logs**: Export all logs to console (can be extended to share)

### Service Status
- **Notifications**: Shows authorization status
- **AI Service**: Shows availability status
- **Traffic Rules**: Shows number of loaded rules
- **Onboarding**: Shows completion status

### Debug Logs
- **Real-time logging**: All app actions are logged with timestamps
- **Log levels**: INFO, SUCCESS, WARNING, ERROR
- **Service tracking**: Each log entry shows which service generated it
- **Auto-cleanup**: Keeps only the last 100 logs

### Performance Metrics
- **Memory Usage**: Current memory consumption
- **Battery Level**: Device battery percentage
- **Thermal State**: Device thermal status (Nominal, Fair, Serious, Critical)

### Network Debug
- **AI Service Status**: Shows if AI service is available
- **Request Tracking**: Monitors network requests (when implemented)

### Storage Debug
- **Documents Directory**: Shows if accessible
- **Cache Status**: Cache information
- **UserDefaults**: Shows if accessible

## 📱 Debug Mode Activation

Debug mode is automatically enabled in:
- **Development builds** (DEBUG configuration)
- **Simulator** (automatically detected)
- **Release builds** (disabled by default)

## 📊 Log Levels

### INFO (Blue)
- General information about app state
- User actions and navigation
- Service status changes

### SUCCESS (Green)
- Successful operations
- Completed tasks
- Positive outcomes

### WARNING (Orange)
- Non-critical issues
- Deprecated features
- Performance warnings

### ERROR (Red)
- Critical errors
- Failed operations
- Network or storage issues

## 🔍 What Gets Logged

### App State Changes
- View appearances/disappearances
- Tab changes
- Navigation events

### User Actions
- Button taps
- Form submissions
- Settings changes

### Service Operations
- Notification requests
- AI service calls
- Data loading operations

### System Events
- Memory usage changes
- Battery level changes
- Thermal state changes

## 🛠️ Custom Debug Logging

You can add custom debug logs anywhere in the app:

```swift
// Basic logging
DebugManager.shared.addDebugLog("Custom message", level: .info, service: "CustomService")

// With service context
DebugManager.shared.addDebugLog("User tapped button", level: .info, service: "UserInterface")

// Error logging
DebugManager.shared.addDebugLog("API call failed", level: .error, service: "NetworkService")
```

## 📤 Exporting Debug Information

### Console Output
All debug logs are automatically printed to the console in development builds.

### Log Export
Use the "Export Logs" button to get a formatted text representation of all logs.

### Custom Export
Extend the `exportLogs()` function to add custom export formats (JSON, CSV, etc.).

## 🎯 Testing Scenarios

### Notification Testing
1. Open Debug Panel
2. Tap "Test Notification"
3. Wait 1 minute for notification
4. Check logs for success/failure

### Onboarding Reset
1. Open Debug Panel
2. Tap "Reset Onboarding"
3. App will return to onboarding flow
4. Useful for testing onboarding multiple times

### Performance Monitoring
1. Enable "Performance Metrics" in Debug Options
2. Monitor memory usage during app usage
3. Check thermal state during intensive operations

## 🔧 Debug Configuration

### Enable/Disable Features
- **Performance Metrics**: Toggle performance monitoring
- **Network Debug**: Toggle network request logging
- **Storage Debug**: Toggle storage operation logging

### Log Management
- **Auto-cleanup**: Automatically removes old logs
- **Log limit**: Configurable maximum log count
- **Service filtering**: Filter logs by service

## 🚨 Troubleshooting

### Debug Panel Not Showing
- Check if debug mode is enabled
- Verify you're in development/simulator
- Check console for debug initialization logs

### Logs Not Appearing
- Ensure logging is enabled
- Check if debug mode is active
- Verify service names in log calls

### Performance Issues
- Monitor memory usage in debug panel
- Check thermal state
- Review recent log entries for errors

## 📱 iOS Compatibility

All debug features are compatible with:
- **iOS 15.0+** (minimum deployment target)
- **iOS 16.0+** (full feature support)
- **iOS 17.0+** (latest features)

## 🔮 Future Enhancements

Potential improvements for the debug system:
- **Remote logging**: Send logs to external services
- **Crash reporting**: Automatic crash detection and reporting
- **Performance profiling**: Detailed performance analysis
- **User analytics**: Track user behavior patterns
- **A/B testing**: Support for feature testing

## 📞 Support

For issues with the debug system:
1. Check console output for error messages
2. Review debug logs for clues
3. Verify iOS version compatibility
4. Check build configuration

---

**Note**: Debug features are intended for development and testing only. Consider disabling or removing debug functionality in production releases.
