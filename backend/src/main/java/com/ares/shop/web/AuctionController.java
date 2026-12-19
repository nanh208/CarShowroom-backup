package com.ares.shop.web;

import com.ares.shop.model.*;
import com.ares.shop.repo.*;
import com.ares.shop.service.AuctionService;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.*;

@RestController
public class AuctionController {
    private final AuctionRepo auctions; private final BidRepo bids; private final AuctionService service; private final AuctionProxyBidRepo proxies;
    @org.springframework.beans.factory.annotation.Autowired(required = false) private com.ares.shop.service.PublicCatalogCacheService cache;

    public AuctionController(AuctionRepo auctions, BidRepo bids, AuctionService service, AuctionProxyBidRepo proxies) {
        this.auctions = auctions; this.bids = bids; this.service = service; this.proxies = proxies;
    }

    @GetMapping("/api/auctions")
    public List<Auction> list() {
        java.util.function.Supplier<List<Auction>> loader = () -> auctions.findAllByOrderByEndTimeAsc().stream().filter(a -> !a.cancelled)
                .sorted(Comparator.comparing((Auction a) -> a.getStatus().ordinal() == 1 ? 0 : a.getStatus().ordinal() == 0 ? 1 : 2))
                .toList();
        return cache == null ? loader.get() : cache.getOrLoad("auctions:list", java.time.Duration.ofSeconds(10), loader);
    }

    @GetMapping("/api/auctions/{id}")
    @Transactional
    public Map<String, Object> detail(@PathVariable Long id) {
        Auction a = auctions.findById(id).orElseThrow(() -> ApiException.notFound("Không tìm thấy phiên đấu giá"));
        if (a.getStatus() == Enums.AuctionStatus.ENDED && !a.finalized) a = service.finalizeOne(a);
        User me = Current.userOrNull();
        var top = bids.findFirstByAuctionIdOrderByAmountDesc(id);
        Map<String, Object> m = new LinkedHashMap<>();
        m.put("auction", a);
        m.put("bids", bids.findTop30ByAuctionIdOrderByAmountDesc(id));
        m.put("serverTime", LocalDateTime.now());
        m.put("leading", me != null && top.isPresent() && top.get().user.id.equals(me.id));
        m.put("youWon", me != null && a.winner != null && a.winner.id.equals(me.id));
        m.put("myMaxBid", me == null ? null : proxies.findByAuctionIdAndUserId(id, me.id).map(p -> p.maxAmount).orElse(null));
        return m;
    }

    public record BidReq(long amount) {}

    @PostMapping("/api/auctions/{id}/bids")
    public Bid bid(@PathVariable Long id, @RequestBody BidReq r) {
        Bid b = service.placeBid(id, Current.user(), r.amount());
        if (cache != null) cache.evictPrefix("auctions:");
        return b;
    }

    @PostMapping("/api/auctions/{id}/auto-bid")
    public Map<String, Object> setAutoBid(@PathVariable Long id, @RequestBody BidReq r) {
        return service.setProxyBid(id, Current.user(), r.amount());
    }

    @DeleteMapping("/api/auctions/{id}/auto-bid")
    public Map<String, Object> cancelAutoBid(@PathVariable Long id) {
        service.cancelProxyBid(id, Current.user());
        return Map.of("ok", true);
    }

    @GetMapping("/api/account/bids")
    public List<Map<String, Object>> myBids() {
        List<Map<String, Object>> out = new ArrayList<>();
        for (Bid b : bids.findByUserIdOrderByCreatedAtDesc(Current.user().id)) {
            out.add(Map.of("id", b.id, "amount", b.amount, "createdAt", b.createdAt, "auctionId", b.auction.id,
                    "auctionTitle", b.auction.title, "status", b.auction.getStatus(), "currentPrice", b.auction.currentPrice,
                    "won", b.auction.winner != null && b.auction.winner.id.equals(Current.user().id),
                    "orderCode", Objects.toString(b.auction.orderCode, "")));
        }
        return out;
    }

    // ===== Admin =====
    @GetMapping("/api/admin/auctions")
    public List<Auction> adminList() { return auctions.findAll(org.springframework.data.domain.Sort.by("id").descending()); }

    @PostMapping("/api/admin/auctions")
    @Transactional
    public Auction create(@RequestBody Auction a) {
        a.id = null; a.bidCount = 0; a.currentPrice = a.startPrice; a.finalized = false; a.cancelled = false; a.winner = null; a.orderCode = null; a.stockReserved = false;
        validate(a);
        if (a.productId == null) {
            throw ApiException.bad("Vui lòng chọn sản phẩm đang có trong kho để đưa lên đấu giá");
        }
        Auction saved = auctions.save(a);
        service.reserveStock(saved, Current.user().email);
        saved = auctions.save(saved);
        if (cache != null) cache.evictPrefix("auctions:");
        return saved;
    }

    @PutMapping("/api/admin/auctions/{id}")
    @Transactional
    public Auction update(@PathVariable Long id, @RequestBody Auction in) {
        Auction a = auctions.findById(id).orElseThrow(() -> ApiException.notFound("Không tìm thấy"));
        boolean productChanged = !Objects.equals(a.productId, in.productId) || !Objects.equals(a.variantId, in.variantId);
        if (productChanged) {
            if (a.bidCount > 0) throw ApiException.bad("Không thể đổi sản phẩm kho khi phiên đấu giá đã có lượt đặt giá");
            if (in.productId == null) throw ApiException.bad("Vui lòng chọn sản phẩm đang có trong kho để đưa lên đấu giá");
            if (!a.cancelled && !a.finalized) {
                service.releaseStock(a, "Hoàn kho đổi sản phẩm đấu giá #" + a.id, Current.user().email);
                a.productId = in.productId;
                a.variantId = in.variantId;
                service.reserveStock(a, Current.user().email);
            } else {
                a.productId = in.productId;
                a.variantId = in.variantId;
            }
        }
        a.title = in.title; a.brandName = in.brandName; a.year = in.year; a.mileage = in.mileage; a.description = in.description;
        a.images = in.images; a.specs = in.specs; a.minIncrement = in.minIncrement; a.endTime = in.endTime; a.startTime = in.startTime;
        if (a.bidCount == 0) { a.startPrice = in.startPrice; a.currentPrice = in.startPrice; }
        if (a.finalized && a.endTime != null && a.endTime.isAfter(LocalDateTime.now()) && a.winner == null) {
            a.finalized = false;
            if (!a.cancelled && !a.isStockReserved() && a.productId != null) {
                service.reserveStock(a, Current.user().email);
            }
        }
        Auction saved = auctions.save(validate(a));
        if (cache != null) cache.evictPrefix("auctions:");
        return saved;
    }

    @PostMapping("/api/admin/auctions/{id}/cancel")
    @Transactional
    public Auction cancel(@PathVariable Long id) {
        Auction a = auctions.findById(id).orElseThrow(() -> ApiException.notFound("Không tìm thấy"));
        if (!a.cancelled && !a.finalized) {
            service.releaseStock(a, "Hoàn kho huỷ phiên đấu giá #" + a.id, Current.user().email);
        }
        a.cancelled = true;
        Auction saved = auctions.save(a);
        if (cache != null) cache.evictPrefix("auctions:");
        return saved;
    }

    @PostMapping("/api/admin/auctions/{id}/close")
    @Transactional
    public Auction closeNow(@PathVariable Long id) {
        Auction a = auctions.findById(id).orElseThrow(() -> ApiException.notFound("Không tìm thấy"));
        a.endTime = LocalDateTime.now().minusSeconds(1); auctions.save(a);
        Auction saved = service.finalizeOne(a);
        if (cache != null) cache.evictPrefix("auctions:");
        return saved;
    }

    @GetMapping("/api/admin/auctions/{id}/bids")
    public List<Map<String, Object>> adminBids(@PathVariable Long id) {
        return bids.findTop30ByAuctionIdOrderByAmountDesc(id).stream().map(b -> Map.<String, Object>of(
                "id", b.id, "amount", b.amount, "createdAt", b.createdAt, "name", Objects.toString(b.user.fullName, ""),
                "email", b.user.email)).toList();
    }

    private Auction validate(Auction a) {
        if (a.title == null || a.title.isBlank()) throw ApiException.bad("Tên xe bắt buộc");
        if (a.startPrice <= 0 || a.minIncrement <= 0) throw ApiException.bad("Giá khởi điểm và bước giá phải > 0");
        if (a.endTime == null) throw ApiException.bad("Thiếu thời gian kết thúc");
        if (a.startTime == null) a.startTime = LocalDateTime.now();
        if (!a.endTime.isAfter(a.startTime)) throw ApiException.bad("Thời gian kết thúc phải sau thời gian bắt đầu");
        return a;
    }
}
