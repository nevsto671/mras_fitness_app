import { Tabs } from 'expo-router'

export default function ClientLayout() {
  return (
    <Tabs
      screenOptions={{
        headerShown: false,
        tabBarStyle: { backgroundColor: '#0D0D0D', borderTopColor: '#1A1A1A' },
        tabBarActiveTintColor: '#E5FF3A',
        tabBarInactiveTintColor: '#666666',
      }}
    >
      <Tabs.Screen name="index" options={{ title: 'Today' }} />
      <Tabs.Screen name="workout" options={{ title: 'Workout', href: null }} />
      <Tabs.Screen name="checkin" options={{ title: 'Check-in', href: null }} />
      <Tabs.Screen name="progress" options={{ title: 'Progress' }} />
      <Tabs.Screen name="chat" options={{ title: 'Chat' }} />
    </Tabs>
  )
}
