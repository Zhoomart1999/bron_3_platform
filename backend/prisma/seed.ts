import { PrismaClient, Role, BookingStatus, TicketStatus } from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
    const password = await bcrypt.hash('password123', 10);

    // 1. Create Users
    const admin = await prisma.user.upsert({
        where: { email: 'admin@platform.com' },
        update: {},
        create: {
            email: 'admin@platform.com',
            password,
            name: 'Global Admin',
            role: Role.ADMIN,
        },
    });

    // Removed single owner creation here. Will create per venue below.

    // 2. Create Businesses
    const venues = [
        {
            name: 'Sky Lounge & Grill',
            slug: 'sky-lounge',
            category: 'Restaurants',
            city: 'Bishkek',
            description: 'Premium rooftop dining experience with a panoramic view.',
            image: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4',
        },
        {
            name: 'Neon Beats Club',
            slug: 'neon-beats',
            category: 'Clubs',
            city: 'Almaty',
            description: 'The most vibrant electronic music venue in central Asia.',
            image: 'https://images.unsplash.com/photo-1566737236500-c8ac43014a67',
        },
        {
            name: 'Starlight Cinema',
            slug: 'starlight-cinema',
            category: 'Cinemas',
            city: 'Tashkent',
            description: 'IMAX experience with premium lounge seats.',
            image: 'https://images.unsplash.com/photo-1489599849927-2ee91cede3ba',
        }
    ];

    let ownerCounter = 1;
    for (const v of venues) {
        const owner = await prisma.user.upsert({
            where: { email: `owner${ownerCounter}@venue.com` },
            update: {},
            create: {
                email: `owner${ownerCounter}@venue.com`,
                password,
                name: `Owner ${ownerCounter}`,
                role: Role.BUSINESS,
            },
        });
        ownerCounter++;
        const business = await prisma.business.upsert({
            where: { slug: v.slug },
            update: {},
            create: {
                ...v,
                approved: true,
                ownerId: owner.id,
                rating: 4.5 + Math.random() * 0.5,
            },
        });



        // Create Events for each business
        await prisma.event.create({
            data: {
                name: `${v.name} Grand Opening`,
                description: 'Join us for a spectacular night of celebration.',
                date: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000), // Next week
                price: 50.0,
                quantity: 100,
                image: v.image,
                businessId: business.id,
            }
        });
    }

    console.log('Seeding completed! 🚀');
}

main()
    .catch((e) => {
        console.error(e);
        process.exit(1);
    })
    .finally(async () => {
        await prisma.$disconnect();
    });
