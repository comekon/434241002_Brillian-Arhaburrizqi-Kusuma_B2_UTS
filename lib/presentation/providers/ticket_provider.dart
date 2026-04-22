import 'package:flutter/material.dart';
import '../../domain/entities/ticket.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../../data/repositories/mock_ticket_repository.dart';

class TicketProvider extends ChangeNotifier {
  final TicketRepository _ticketRepository = MockTicketRepository();

  List<Ticket> _tickets = [];
  Ticket? _selectedTicket;
  Map<String, int> _statistics = {};
  bool _isLoading = false;
  String? _error;
  TicketStatus? _filterStatus;
  String _searchQuery = '';

  List<Ticket> get tickets {
    var filtered = _filterStatus != null
        ? _tickets.where((t) => t.status == _filterStatus).toList()
        : _tickets;
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((t) =>
        t.title.toLowerCase().contains(query) ||
        t.description.toLowerCase().contains(query) ||
        t.category.toLowerCase().contains(query)
      ).toList();
    }
    return filtered;
  }
  List<Ticket> get allTickets => _tickets;
  Ticket? get selectedTicket => _selectedTicket;
  Map<String, int> get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get error => _error;
  TicketStatus? get filterStatus => _filterStatus;

  Future<void> loadTickets({String? userId}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _tickets = await _ticketRepository.getTickets(userId: userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTicketById(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedTicket = await _ticketRepository.getTicketById(id);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTicket(Ticket ticket) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newTicket = await _ticketRepository.createTicket(ticket);
      _tickets.insert(0, newTicket);
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateTicketStatus(String ticketId, TicketStatus status) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _ticketRepository.updateTicketStatus(ticketId, status);
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = updated;
      }
      if (_selectedTicket?.id == ticketId) {
        _selectedTicket = updated;
      }
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> assignTicket(String ticketId, String helpdeskId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _ticketRepository.assignTicket(ticketId, helpdeskId);
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = updated;
      }
      if (_selectedTicket?.id == ticketId) {
        _selectedTicket = updated;
      }
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addComment(String ticketId, String userId, String userName, String content) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _ticketRepository.addComment(ticketId, userId, userName, content);
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = updated;
      }
      _selectedTicket = updated;
      _error = null;
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStatistics() async {
    try {
      _statistics = await _ticketRepository.getTicketStatistics();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
    }
  }

  void setFilterStatus(TicketStatus? status) {
    _filterStatus = status;
    notifyListeners();
  }

  void clearFilter() {
    _filterStatus = null;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
