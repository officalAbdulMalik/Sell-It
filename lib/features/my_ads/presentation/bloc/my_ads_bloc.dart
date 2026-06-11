import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'my_ads_event.dart';
import 'my_ads_state.dart';

class MyAdsBloc extends Bloc<MyAdsEvent, MyAdsState> {
  MyAdsBloc() : super(MyAdsInitial()) {
    on<GetMyAdsRequested>(_onGetMyAdsRequested);
  }

  Future<void> _onGetMyAdsRequested(
    GetMyAdsRequested event,
    Emitter<MyAdsState> emit,
  ) async {
    emit(MyAdsLoading());

    // Static dummy data – no API call
    await Future.delayed(const Duration(milliseconds: 300));

    final ads = [
      MyAdModel(
        id: '1',
        title: 'iPhone 15 Pro Max 256GB – Natural Titanium',
        price: 'Rs250,000',
        location: 'Austin, TX',
        date: 'Jun 5',
        category: 'Electronics',
        adNumber: '#71033',
        imageUrl:
            'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400&q=80',
        status: 'rejected',
        badge: null,
        rejectionTitle: 'Policy Violation',
        rejectionReason: 'Prohibited item — firearms accessories not allowed',
        views: 3892,
        likes: 124,
        comments: 67,
        shares: 67,
      ),
      MyAdModel(
        id: '2b',
        title: 'iPhone 15 Pro Max 256GB – Natural Titanium',
        price: 'Rs250,000',
        location: 'Austin, TX',
        date: 'Jun 5',
        category: 'Electronics',
        adNumber: '#71033',
        imageUrl:
            'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400&q=80',
        status: 'rejected',
        badge: null,
        rejectionTitle: 'Missing Images',
        rejectionReason: 'Minimum 3 photos required, only 1 uploaded',
        views: 210,
        likes: 18,
        comments: 4,
        shares: 2,
      ),
      MyAdModel(
        id: '2',
        title: 'Toyota Camry 2021 LE – Low Mileage',
        price: 'Rs1,240',
        location: 'Austin, TX',
        date: 'Jun 5',
        category: 'Cars & Vehicles',
        adNumber: '#71033',
        imageUrl:
            'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=400&q=80',
        status: 'active',
        badge: 'featured',
        views: 3892,
        likes: 124,
        comments: 67,
        shares: 67,
      ),
      MyAdModel(
        id: '3',
        title: 'iPhone 15 Pro Max 256GB – Natural Titanium',
        price: 'Rs250,000',
        location: 'Austin, TX',
        date: 'Jun 5',
        category: 'Electronics',
        adNumber: '#71033',
        imageUrl:
            'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400&q=80',
        status: 'active',
        badge: 'trending',
        views: 3892,
        likes: 124,
        comments: 67,
        shares: 67,
      ),
      MyAdModel(
        id: '4',
        title: 'MacBook Pro 14" M3 – Space Gray',
        price: 'Rs450,000',
        location: 'Lahore, PK',
        date: 'Jun 3',
        category: 'Electronics',
        adNumber: '#71034',
        imageUrl:
            'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=400&q=80',
        status: 'pending',
        views: 1200,
        likes: 56,
        comments: 12,
        shares: 8,
      ),
      MyAdModel(
        id: '5',
        title: 'iPhone 15 Pro Max 256GB – Natural Titanium',
        price: 'Rs250,000',
        location: 'Austin, TX',
        date: 'Jun 5',
        category: 'Electronics',
        adNumber: '#71033',
        imageUrl:
            'https://images.unsplash.com/photo-1695048133142-1a20484d2569?w=400&q=80',
        status: 'sold',
        views: 2100,
        likes: 90,
        comments: 30,
        shares: 15,
      ),
      MyAdModel(
        id: '6',
        title: 'iPhone 15 Pro Max 256GB – Natural Titanium',
        price: 'Rs250,000',
        location: 'Austin, TX',
        date: 'Jun 5',
        category: 'Electronics',
        adNumber: '#71033',
        imageUrl:
            'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?w=400&q=80',
        status: 'expired',
        views: 1800,
        likes: 72,
        comments: 20,
        shares: 10,
      ),
      MyAdModel(
        id: '7',
        title: 'iPhone 15 Pro Max 256GB – Natural Titanium',
        price: 'Rs250,000',
        location: 'Austin, TX',
        date: 'Jun 5',
        category: 'Electronics',
        adNumber: '#71033',
        imageUrl:
            'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=400&q=80',
        status: 'paused',
        views: 950,
        likes: 34,
        comments: 8,
        shares: 5,
      ),
    ];

    emit(MyAdsLoaded(ads: ads));
  }
}
