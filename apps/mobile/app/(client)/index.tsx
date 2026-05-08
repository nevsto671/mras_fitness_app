import { View, Text, ScrollView } from 'react-native'

export default function TodayView() {
  return (
    <ScrollView style={{ flex: 1, backgroundColor: '#0D0D0D' }}>
      <View style={{ padding: 24 }}>
        <Text style={{ color: '#E5FF3A', fontSize: 12, fontWeight: '600', letterSpacing: 2 }}>
          TODAY
        </Text>
        <Text style={{ color: '#FFFFFF', fontSize: 28, fontWeight: '700', marginTop: 4 }}>
          Good morning
        </Text>
      </View>
    </ScrollView>
  )
}
