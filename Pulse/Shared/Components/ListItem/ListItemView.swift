import SwiftUI

struct ListItemView: View {

    let item: ListItemModel

    var body: some View {

        HStack(spacing: 12) {

            Image(systemName: item.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Color(red: 35/255, green: 36/255, blue: 41/255))
                )

            VStack(alignment: .leading, spacing: 4) {

                Text(item.title)
                    .font(.headline)
                    .lineLimit(2)

                Text(item.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(item.value)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.theme.primary)
        }.padding()
        
    }
}
